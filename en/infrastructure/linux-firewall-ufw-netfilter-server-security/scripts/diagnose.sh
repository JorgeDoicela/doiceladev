#!/usr/bin/env bash
# Baseline network and firewall diagnostics (read-only)
# Usage: sudo ./scripts/diagnose.sh

set -euo pipefail
export LC_ALL=C

if [[ "${EUID}" -ne 0 ]]; then
  echo "[ERROR] Run this script with root privileges (sudo ./scripts/diagnose.sh)." >&2
  exit 1
fi

echo "============================================================"
echo " BASELINE PERIMETER & NETWORK DIAGNOSTICS (BEFORE)"
echo "============================================================"

echo ""
echo "[1/7] Operating System, Kernel & Primary Interface"
if [[ -r /etc/os-release ]]; then
  grep -E '^(PRETTY_NAME|VERSION_ID)=' /etc/os-release || true
fi
uname -sr
if command -v ip >/dev/null 2>&1; then
  PRIMARY_IF="$(ip route get 1.1.1.1 2>/dev/null | awk '{for (i=1; i<=NF; i++) if ($i=="dev") {print $(i+1); exit}}' || true)"
  echo "Primary egress interface: ${PRIMARY_IF:-unknown}"
  ip -brief addr
fi

echo ""
echo "[2/7] Netfilter Backend (iptables / nftables)"
if command -v update-alternatives >/dev/null 2>&1 && update-alternatives --query iptables >/dev/null 2>&1; then
  update-alternatives --display iptables | grep -E '^(iptables|  link|  best)' || true
fi
if command -v nft >/dev/null 2>&1; then
  echo "nftables installed: $(nft --version)"
else
  echo "nftables not installed."
fi
if [[ -r /proc/sys/net/netfilter/nf_conntrack_max ]]; then
  echo "nf_conntrack module: loaded"
else
  echo "nf_conntrack module: not loaded yet"
fi

echo ""
echo "[3/7] Listening Sockets (TCP/UDP)"
ss -tulnp

echo ""
echo "[4/7] Current UFW Status & IPv6 Support"
if command -v ufw >/dev/null 2>&1; then
  if [[ -r /etc/default/ufw ]]; then
    grep -E '^IPV6=' /etc/default/ufw || echo "IPV6 not defined in /etc/default/ufw"
  fi
  ufw status verbose || true
else
  echo "UFW not installed."
fi

echo ""
echo "[5/7] Current Fail2Ban Status"
if command -v fail2ban-client >/dev/null 2>&1; then
  systemctl is-active fail2ban || true
  fail2ban-client status sshd 2>/dev/null || echo "Jail [sshd] is not active."
else
  echo "Fail2Ban not installed."
fi

echo ""
echo "[6/7] Docker Containers Publishing Ports"
if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
  DOCKER_PORTS="$(docker ps --format '  {{.Names}}\t{{.Ports}}' | grep -E '->' || true)"
  if [[ -n "${DOCKER_PORTS}" ]]; then
    echo "${DOCKER_PORTS}"
  else
    echo "  No containers publishing ports."
  fi
else
  echo "  Docker not installed or daemon inactive."
fi

echo ""
echo "[7/7] Network & Kernel sysctl Parameters"
for key in \
  net.ipv4.tcp_syncookies \
  net.ipv4.tcp_rfc1337 \
  net.ipv4.conf.all.accept_redirects \
  net.ipv4.conf.default.accept_redirects \
  net.ipv4.conf.all.secure_redirects \
  net.ipv4.conf.default.secure_redirects \
  net.ipv6.conf.all.accept_redirects \
  net.ipv6.conf.default.accept_redirects \
  net.ipv4.conf.all.send_redirects \
  net.ipv4.conf.default.send_redirects \
  net.ipv4.conf.all.accept_source_route \
  net.ipv4.conf.default.accept_source_route \
  net.ipv6.conf.all.accept_source_route \
  net.ipv6.conf.default.accept_source_route \
  net.ipv4.icmp_echo_ignore_broadcasts \
  net.ipv4.icmp_ignore_bogus_error_responses \
  net.ipv4.conf.all.rp_filter \
  net.ipv4.conf.default.rp_filter \
  net.netfilter.nf_conntrack_max \
  kernel.randomize_va_space \
  kernel.kptr_restrict \
  kernel.dmesg_restrict \
  fs.suid_dumpable; do
  val="$(sysctl -n "${key}" 2>/dev/null || echo 'N/A')"
  printf "  %-44s = %s\n" "${key}" "${val}"
done

echo ""
echo "Diagnostics completed."
