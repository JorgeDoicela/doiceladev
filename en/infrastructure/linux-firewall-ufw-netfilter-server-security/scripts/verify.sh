#!/usr/bin/env bash
# Automated post-hardening verification for UFW, Fail2Ban, and sysctl (read-only)
# Usage: sudo ./scripts/verify.sh

set -euo pipefail
export LC_ALL=C

if [[ "${EUID}" -ne 0 ]]; then
  echo "[ERROR] Run this script with root privileges (sudo ./scripts/verify.sh)." >&2
  exit 1
fi

PASS_COUNT=0
WARN_COUNT=0
FAIL_COUNT=0

check_ok()   { PASS_COUNT=$((PASS_COUNT + 1)); echo "[OK]   $1"; }
check_warn() { WARN_COUNT=$((WARN_COUNT + 1)); echo "[WARN] $1"; }
check_fail() { FAIL_COUNT=$((FAIL_COUNT + 1)); echo "[FAIL] $1"; }

echo "============================================================"
echo " PERIMETER HARDENING VERIFICATION (AFTER)"
echo "============================================================"

# 1. Dual-Stack IPv6 support in UFW
if [[ -r /etc/default/ufw ]] && grep -Eq '^IPV6=yes$' /etc/default/ufw; then
  check_ok "Dual-Stack IPv6 support enabled in /etc/default/ufw"
else
  check_fail "IPV6=yes is not enabled in /etc/default/ufw"
fi

# 2. UFW status and default policies
if command -v ufw >/dev/null 2>&1; then
  UFW_STATUS="$(ufw status verbose 2>/dev/null || true)"
  if echo "${UFW_STATUS}" | grep -q '^Status: active'; then
    check_ok "UFW is active"
  else
    check_fail "UFW is not active"
  fi

  if echo "${UFW_STATUS}" | grep -q 'Default: deny (incoming)'; then
    check_ok "Default incoming policy is deny (Default Deny)"
  else
    check_fail "Default incoming policy is not deny"
  fi

  if echo "${UFW_STATUS}" | grep -Eq 'deny \(routed\)|disabled \(routed\)'; then
    check_ok "Default routed policy is restricted"
  else
    check_warn "Review UFW routed policy (deny is recommended)"
  fi

  if echo "${UFW_STATUS}" | grep -Eq 'LIMIT'; then
    check_ok "Rate-limiting rule (LIMIT) present in UFW"
  else
    check_warn "No LIMIT rule detected in UFW (recommended for SSH)"
  fi
else
  check_fail "UFW is not installed"
fi

# 3. Ensure the anti-lockout rollback timer is not still running
if command -v systemctl >/dev/null 2>&1 && systemctl is-active --quiet ufw-safety-rollback.timer 2>/dev/null; then
  check_warn "ufw-safety-rollback.timer is still active (it will disable UFW when it fires). Stop it with: sudo systemctl stop ufw-safety-rollback.timer"
else
  check_ok "No pending ufw-safety-rollback.timer found"
fi

# 4. Anti-scan rules in before.rules (IPv4) and before6.rules (IPv6)
if [[ -r /etc/ufw/before.rules ]] \
  && grep -Eq -- '--tcp-flags ALL NONE -j DROP' /etc/ufw/before.rules \
  && grep -Eq -- '--tcp-flags ALL FIN,PSH,URG -j DROP' /etc/ufw/before.rules; then
  check_ok "IPv4 anti-scan rules (NULL and Xmas) present in /etc/ufw/before.rules"
else
  check_warn "IPv4 anti-scan rules (NULL / Xmas FIN,PSH,URG) not detected in /etc/ufw/before.rules"
fi

if [[ -r /etc/ufw/before6.rules ]] \
  && grep -Eq -- '--tcp-flags ALL NONE -j DROP' /etc/ufw/before6.rules \
  && grep -Eq -- '--tcp-flags ALL FIN,PSH,URG -j DROP' /etc/ufw/before6.rules; then
  check_ok "IPv6 anti-scan rules (NULL and Xmas) present in /etc/ufw/before6.rules"
else
  check_warn "IPv6 anti-scan rules not detected in /etc/ufw/before6.rules (Dual-Stack parity)"
fi

# 5. Fail2Ban active with [sshd] jail and nftables backend
if command -v fail2ban-client >/dev/null 2>&1 && systemctl is-active --quiet fail2ban; then
  if fail2ban-client status sshd >/dev/null 2>&1; then
    check_ok "Fail2Ban is active with [sshd] jail enabled"
  else
    check_fail "Fail2Ban is active but [sshd] jail is not enabled"
  fi

  if command -v nft >/dev/null 2>&1; then
    if nft list tables 2>/dev/null | grep -Eq 'f2b-table'; then
      check_ok "Fail2Ban nftables table (f2b-table) is active in the kernel"
    else
      check_warn "Fail2Ban nftables table f2b-table not created yet (normal if no bans occurred yet, or verify banaction=nftables)"
    fi
  fi
else
  check_fail "fail2ban service is inactive or not installed"
fi

# 6. Expected sysctl parameters (1:1 parity with configs/99-hardening.conf)
check_sysctl() {
  local key="$1"
  local expected="$2"
  local actual
  actual="$(sysctl -n "${key}" 2>/dev/null || echo 'N/A')"
  if [[ "${actual}" == "${expected}" ]]; then
    check_ok "sysctl ${key} = ${actual}"
  else
    check_fail "sysctl ${key} = ${actual} (expected: ${expected})"
  fi
}

check_sysctl "net.ipv4.tcp_syncookies" "1"
check_sysctl "net.ipv4.tcp_rfc1337" "1"
check_sysctl "net.ipv4.conf.all.accept_redirects" "0"
check_sysctl "net.ipv4.conf.default.accept_redirects" "0"
check_sysctl "net.ipv4.conf.all.secure_redirects" "0"
check_sysctl "net.ipv4.conf.default.secure_redirects" "0"
check_sysctl "net.ipv6.conf.all.accept_redirects" "0"
check_sysctl "net.ipv6.conf.default.accept_redirects" "0"
check_sysctl "net.ipv4.conf.all.send_redirects" "0"
check_sysctl "net.ipv4.conf.default.send_redirects" "0"
check_sysctl "net.ipv4.conf.all.accept_source_route" "0"
check_sysctl "net.ipv4.conf.default.accept_source_route" "0"
check_sysctl "net.ipv6.conf.all.accept_source_route" "0"
check_sysctl "net.ipv6.conf.default.accept_source_route" "0"
check_sysctl "net.ipv4.icmp_echo_ignore_broadcasts" "1"
check_sysctl "net.ipv4.icmp_ignore_bogus_error_responses" "1"
check_sysctl "kernel.randomize_va_space" "2"
check_sysctl "kernel.kptr_restrict" "2"
check_sysctl "kernel.dmesg_restrict" "1"
check_sysctl "fs.suid_dumpable" "0"

# rp_filter accepts 1 (strict) or 2 (loose for asymmetric VPNs)
for rp_key in net.ipv4.conf.all.rp_filter net.ipv4.conf.default.rp_filter; do
  RP_VAL="$(sysctl -n "${rp_key}" 2>/dev/null || echo 'N/A')"
  if [[ "${RP_VAL}" == "1" || "${RP_VAL}" == "2" ]]; then
    check_ok "sysctl ${rp_key} = ${RP_VAL}"
  else
    check_fail "sysctl ${rp_key} = ${RP_VAL} (expected: 1 or 2)"
  fi
done

# nf_conntrack_max requires the nf_conntrack kernel module to be loaded
CONNTRACK_MAX="$(sysctl -n net.netfilter.nf_conntrack_max 2>/dev/null || echo 'N/A')"
if [[ ! "${CONNTRACK_MAX}" =~ ^[0-9]+$ ]]; then
  check_warn "sysctl net.netfilter.nf_conntrack_max = ${CONNTRACK_MAX} (nf_conntrack module not loaded)"
elif [[ "${CONNTRACK_MAX}" -ge 65536 ]]; then
  check_ok "sysctl net.netfilter.nf_conntrack_max = ${CONNTRACK_MAX}"
else
  check_warn "sysctl net.netfilter.nf_conntrack_max = ${CONNTRACK_MAX} (recommended >= 65536)"
fi

# 7. Informative audit of exposed sockets and Docker port bindings
echo ""
echo "Sockets listening on 0.0.0.0 or [::] (verify only expected services are exposed):"
ss -tulnp | grep -E '0\.0\.0\.0:|\[::\]:|\*:' || echo "  None."

if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
  EXPOSED_DOCKER="$(docker ps --format '{{.Names}}: {{.Ports}}' | grep -E '(0\.0\.0\.0|\[::\]):[0-9]+->' || true)"
  if [[ -n "${EXPOSED_DOCKER}" ]]; then
    echo ""
    check_warn "Docker containers publishing ports on 0.0.0.0 / [::] (may bypass UFW):"
    echo "${EXPOSED_DOCKER}" | sed 's/^/  /'
  fi
fi

echo ""
echo "============================================================"
printf " Summary: OK=%d | WARN=%d | FAIL=%d\n" "${PASS_COUNT}" "${WARN_COUNT}" "${FAIL_COUNT}"
echo "============================================================"

if [[ "${FAIL_COUNT}" -gt 0 ]]; then
  exit 1
fi
