#!/usr/bin/env bash
# Verificacion automatizada post-hardening de firewall, Fail2Ban y sysctl (solo lectura)
# Uso: sudo ./verify.sh

set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "[ERROR] Ejecuta este script con privilegios de root (sudo ./verify.sh)." >&2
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

# 3. Fail2Ban activo con jail sshd
if command -v fail2ban-client >/dev/null 2>&1 && systemctl is-active --quiet fail2ban; then
  if fail2ban-client status sshd >/dev/null 2>&1; then
    check_ok "Fail2Ban activo con jail [sshd] operativa"
  else
    check_fail "Fail2Ban activo pero jail [sshd] no esta habilitada"
  fi
else
  check_fail "Servicio fail2ban inactivo o no instalado"
fi

# 4. Parametros sysctl esperados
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
check_sysctl "net.ipv4.conf.all.accept_redirects" "0"
check_sysctl "net.ipv6.conf.all.accept_redirects" "0"
check_sysctl "net.ipv4.conf.all.send_redirects" "0"
check_sysctl "net.ipv4.conf.all.accept_source_route" "0"
check_sysctl "net.ipv6.conf.all.accept_source_route" "0"
check_sysctl "net.ipv4.icmp_echo_ignore_broadcasts" "1"
check_sysctl "kernel.randomize_va_space" "2"

# rp_filter acepta 1 (strict) o 2 (loose para VPNs)
RP_FILTER="$(sysctl -n net.ipv4.conf.all.rp_filter 2>/dev/null || echo 'N/A')"
if [[ "${RP_FILTER}" == "1" || "${RP_FILTER}" == "2" ]]; then
  check_ok "sysctl net.ipv4.conf.all.rp_filter = ${RP_FILTER}"
else
  check_fail "sysctl net.ipv4.conf.all.rp_filter = ${RP_FILTER} (esperado: 1 o 2)"
fi

# 5. Alerta informativa de sockets escuchando en todas las interfaces (0.0.0.0 / [::])
echo ""
echo "Sockets escuchando en 0.0.0.0 o [::] (verificar que solo sean servicios esperados):"
ss -tulnp | grep -E '0\.0\.0\.0:|\[::\]:|\*:' || echo "  Ninguno."

echo ""
echo "============================================================"
printf " Resumen: OK=%d | WARN=%d | FAIL=%d\n" "${PASS_COUNT}" "${WARN_COUNT}" "${FAIL_COUNT}"
echo "============================================================"

if [[ "${FAIL_COUNT}" -gt 0 ]]; then
  exit 1
fi
