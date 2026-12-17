#!/usr/bin/env bash
# Diagnostico inicial de red y firewall (solo lectura)
# Uso: sudo ./diagnose.sh

set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "[ERROR] Ejecuta este script con privilegios de root (sudo ./diagnose.sh)." >&2
  exit 1
fi

echo "============================================================"
echo " DIAGNOSTICO INICIAL DE PERIMETRO Y RED (ANTES)"
echo "============================================================"

echo ""
echo "[1/6] Sistema Operativo y Kernel"
if [[ -r /etc/os-release ]]; then
  grep -E '^(PRETTY_NAME|VERSION_ID)=' /etc/os-release
fi
uname -sr

echo ""
echo "[2/6] Backend de Netfilter (iptables / nftables)"
if command -v update-alternatives >/dev/null 2>&1 && update-alternatives --query iptables >/dev/null 2>&1; then
  update-alternatives --display iptables | grep -E '^(iptables|  link|  best)' || true
fi
if command -v nft >/dev/null 2>&1; then
  echo "nftables instalado: $(nft --version)"
else
  echo "nftables no instalado."
fi

echo ""
echo "[3/6] Sockets en escucha (TCP/UDP)"
ss -tulnp

echo ""
echo "[4/6] Estado actual de UFW y soporte IPv6"
if command -v ufw >/dev/null 2>&1; then
  if [[ -r /etc/default/ufw ]]; then
    grep -E '^IPV6=' /etc/default/ufw || echo "IPV6 no definido en /etc/default/ufw"
  fi
  ufw status verbose || true
else
  echo "UFW no instalado."
fi

echo ""
echo "[5/6] Estado actual de Fail2Ban"
if command -v fail2ban-client >/dev/null 2>&1; then
  systemctl is-active fail2ban || true
  fail2ban-client status sshd 2>/dev/null || echo "Jail sshd no activa."
else
  echo "Fail2Ban no instalado."
fi

echo ""
echo "[6/6] Parametros sysctl de red y kernel"
for key in \
  net.ipv4.tcp_syncookies \
  net.ipv4.tcp_rfc1337 \
  net.ipv4.conf.all.accept_redirects \
  net.ipv6.conf.all.accept_redirects \
  net.ipv4.conf.all.send_redirects \
  net.ipv4.conf.all.accept_source_route \
  net.ipv6.conf.all.accept_source_route \
  net.ipv4.icmp_echo_ignore_broadcasts \
  net.ipv4.conf.all.rp_filter \
  net.ipv4.conf.default.rp_filter \
  net.netfilter.nf_conntrack_max \
  kernel.randomize_va_space \
  kernel.kptr_restrict \
  kernel.dmesg_restrict \
  fs.suid_dumpable; do
  val="$(sysctl -n "${key}" 2>/dev/null || echo 'N/A')"
  printf "  %-42s = %s\n" "${key}" "${val}"
done

echo ""
echo "Diagnostico completado."
