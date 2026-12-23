#!/usr/bin/env bash
# Verificacion automatizada post-hardening de firewall, Fail2Ban y sysctl (solo lectura)
# Uso: sudo ./scripts/verify.sh

set -euo pipefail
export LC_ALL=C

if [[ "${EUID}" -ne 0 ]]; then
  echo "[ERROR] Ejecuta este script con privilegios de root (sudo ./scripts/verify.sh)." >&2
  exit 1
fi

PASS_COUNT=0
WARN_COUNT=0
FAIL_COUNT=0

check_ok()   { PASS_COUNT=$((PASS_COUNT + 1)); echo "[OK]   $1"; }
check_warn() { WARN_COUNT=$((WARN_COUNT + 1)); echo "[WARN] $1"; }
check_fail() { FAIL_COUNT=$((FAIL_COUNT + 1)); echo "[FAIL] $1"; }

echo "============================================================"
echo " VERIFICACION DE HARDENING PERIMETRAL (DESPUES)"
echo "============================================================"

# 1. Soporte IPv6 en UFW
if [[ -r /etc/default/ufw ]] && grep -Eq '^IPV6=yes$' /etc/default/ufw; then
  check_ok "Soporte Dual-Stack IPv6 habilitado en /etc/default/ufw"
else
  check_fail "IPV6=yes no esta activo en /etc/default/ufw"
fi

# 2. Estado y politicas de UFW
if command -v ufw >/dev/null 2>&1; then
  UFW_STATUS="$(ufw status verbose 2>/dev/null || true)"
  if echo "${UFW_STATUS}" | grep -q '^Status: active'; then
    check_ok "UFW se encuentra activo"
  else
    check_fail "UFW no esta activo"
  fi

  if echo "${UFW_STATUS}" | grep -q 'Default: deny (incoming)'; then
    check_ok "Politica por defecto entrante: deny (Default Deny)"
  else
    check_fail "La politica entrante por defecto no es deny"
  fi

  if echo "${UFW_STATUS}" | grep -Eq 'deny \(routed\)|disabled \(routed\)'; then
    check_ok "Politica de enrutamiento (routed) restringida"
  else
    check_warn "Revisar politica routed en UFW (se recomienda deny)"
  fi

  if echo "${UFW_STATUS}" | grep -Eq 'LIMIT'; then
    check_ok "Regla de rate-limiting (LIMIT) presente en UFW"
  else
    check_warn "No se detecto ninguna regla LIMIT en UFW (recomendado para SSH)"
  fi
else
  check_fail "UFW no esta instalado"
fi

# 3. Verificar que el temporizador de rescate anti-lockout no quede activo
if command -v systemctl >/dev/null 2>&1 && systemctl is-active --quiet ufw-safety-rollback.timer 2>/dev/null; then
  check_warn "ufw-safety-rollback.timer sigue activo (desactivara UFW al vencer). Detenlo con: sudo systemctl stop ufw-safety-rollback.timer"
else
  check_ok "Sin temporizador ufw-safety-rollback.timer pendiente"
fi

# 4. Reglas anti-scan en before.rules (IPv4) y before6.rules (IPv6)
if [[ -r /etc/ufw/before.rules ]] \
  && grep -Eq -- '--tcp-flags ALL NONE -j DROP' /etc/ufw/before.rules \
  && grep -Eq -- '--tcp-flags ALL FIN,PSH,URG -j DROP' /etc/ufw/before.rules; then
  check_ok "Reglas anti-scan IPv4 (NULL y Xmas) presentes en /etc/ufw/before.rules"
else
  check_warn "Reglas anti-scan IPv4 (NULL / Xmas FIN,PSH,URG) no detectadas en /etc/ufw/before.rules"
fi

if [[ -r /etc/ufw/before6.rules ]] \
  && grep -Eq -- '--tcp-flags ALL NONE -j DROP' /etc/ufw/before6.rules \
  && grep -Eq -- '--tcp-flags ALL FIN,PSH,URG -j DROP' /etc/ufw/before6.rules; then
  check_ok "Reglas anti-scan IPv6 (NULL y Xmas) presentes en /etc/ufw/before6.rules"
else
  check_warn "Reglas anti-scan IPv6 no detectadas en /etc/ufw/before6.rules (paridad Dual-Stack)"
fi

# 5. Fail2Ban activo con jail sshd y backend nftables
if command -v fail2ban-client >/dev/null 2>&1 && systemctl is-active --quiet fail2ban; then
  if fail2ban-client status sshd >/dev/null 2>&1; then
    check_ok "Fail2Ban activo con jail [sshd] operativa"
  else
    check_fail "Fail2Ban activo pero jail [sshd] no esta habilitada"
  fi

  if command -v nft >/dev/null 2>&1; then
    if nft list tables 2>/dev/null | grep -Eq 'f2b-table'; then
      check_ok "Tabla nftables de Fail2Ban (f2b-table) activa en el kernel"
    else
      check_warn "Tabla nftables f2b-table aun no creada (normal si todavia no hubo baneos o revisar banaction=nftables)"
    fi
  fi
else
  check_fail "Servicio fail2ban inactivo o no instalado"
fi

# 6. Parametros sysctl esperados (alineados 1:1 con configs/99-hardening.conf)
check_sysctl() {
  local key="$1"
  local expected="$2"
  local actual
  actual="$(sysctl -n "${key}" 2>/dev/null || echo 'N/A')"
  if [[ "${actual}" == "${expected}" ]]; then
    check_ok "sysctl ${key} = ${actual}"
  else
    check_fail "sysctl ${key} = ${actual} (esperado: ${expected})"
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

# rp_filter acepta 1 (strict) o 2 (loose para VPNs asimetricas)
for rp_key in net.ipv4.conf.all.rp_filter net.ipv4.conf.default.rp_filter; do
  RP_VAL="$(sysctl -n "${rp_key}" 2>/dev/null || echo 'N/A')"
  if [[ "${RP_VAL}" == "1" || "${RP_VAL}" == "2" ]]; then
    check_ok "sysctl ${rp_key} = ${RP_VAL}"
  else
    check_fail "sysctl ${rp_key} = ${RP_VAL} (esperado: 1 o 2)"
  fi
done

# nf_conntrack_max requiere que el modulo nf_conntrack este cargado
CONNTRACK_MAX="$(sysctl -n net.netfilter.nf_conntrack_max 2>/dev/null || echo 'N/A')"
if [[ ! "${CONNTRACK_MAX}" =~ ^[0-9]+$ ]]; then
  check_warn "sysctl net.netfilter.nf_conntrack_max = ${CONNTRACK_MAX} (modulo nf_conntrack no cargado)"
elif [[ "${CONNTRACK_MAX}" -ge 65536 ]]; then
  check_ok "sysctl net.netfilter.nf_conntrack_max = ${CONNTRACK_MAX}"
else
  check_warn "sysctl net.netfilter.nf_conntrack_max = ${CONNTRACK_MAX} (recomendado >= 65536)"
fi

# 7. Auditoria informativa de sockets y exposicion Docker
echo ""
echo "Sockets escuchando en 0.0.0.0 o [::] (verificar que solo sean servicios esperados):"
ss -tulnp | grep -E '0\.0\.0\.0:|\[::\]:|\*:' || echo "  Ninguno."

if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
  EXPOSED_DOCKER="$(docker ps --format '{{.Names}}: {{.Ports}}' | grep -E '(0\.0\.0\.0|\[::\]):[0-9]+->' || true)"
  if [[ -n "${EXPOSED_DOCKER}" ]]; then
    echo ""
    check_warn "Contenedores Docker publicando puertos en 0.0.0.0 / [::] (pueden evadir UFW):"
    echo "${EXPOSED_DOCKER}" | sed 's/^/  /'
  fi
fi

echo ""
echo "============================================================"
printf " Resumen: OK=%d | WARN=%d | FAIL=%d\n" "${PASS_COUNT}" "${WARN_COUNT}" "${FAIL_COUNT}"
echo "============================================================"

if [[ "${FAIL_COUNT}" -gt 0 ]]; then
  exit 1
fi
