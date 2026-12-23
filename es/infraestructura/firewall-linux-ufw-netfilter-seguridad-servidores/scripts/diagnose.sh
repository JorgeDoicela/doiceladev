#!/usr/bin/env bash
# Diagnostico inicial de red y firewall (solo lectura)
# Uso: sudo ./scripts/diagnose.sh

set -euo pipefail
export LC_ALL=C

if [[ "${EUID}" -ne 0 ]]; then
  echo "[ERROR] Ejecuta este script con privilegios de root (sudo ./scripts/diagnose.sh)." >&2
  exit 1
fi

echo "============================================================"
echo " DIAGNOSTICO INICIAL DE PERIMETRO Y RED (ANTES)"
echo "============================================================"

echo ""
echo "[1/7] Sistema Operativo, Kernel e Interfaz Principal"
if [[ -r /etc/os-release ]]; then
  grep -E '^(PRETTY_NAME|VERSION_ID)=' /etc/os-release || true
fi
uname -sr
if command -v ip >/dev/null 2>&1; then
  PRIMARY_IF="$(ip route get 1.1.1.1 2>/dev/null | awk '{for (i=1; i<=NF; i++) if ($i=="dev") {print $(i+1); exit}}' || true)"
  echo "Interfaz principal saliente: ${PRIMARY_IF:-desconocida}"
  ip -brief addr
fi

echo ""
echo "[2/7] Backend de Netfilter (iptables / nftables)"
if command -v update-alternatives >/dev/null 2>&1 && update-alternatives --query iptables >/dev/null 2>&1; then
  update-alternatives --display iptables | grep -E '^(iptables|  link|  best)' || true
fi
if command -v nft >/dev/null 2>&1; then
  echo "nftables instalado: $(nft --version)"
else
  echo "nftables no instalado."
fi
if [[ -r /proc/sys/net/netfilter/nf_conntrack_max ]]; then
  echo "Modulo nf_conntrack: cargado"
else
  echo "Modulo nf_conntrack: no cargado aun"
fi

echo ""
echo "[3/7] Sockets en escucha (TCP/UDP)"
ss -tulnp

echo ""
echo "[4/7] Estado actual de UFW y soporte IPv6"
if command -v ufw >/dev/null 2>&1; then
  if [[ -r /etc/default/ufw ]]; then
    grep -E '^IPV6=' /etc/default/ufw || echo "IPV6 no definido en /etc/default/ufw"
  fi
  ufw status verbose || true
else
  echo "UFW no instalado."
fi

echo ""
echo "[5/7] Estado actual de Fail2Ban"
if command -v fail2ban-client >/dev/null 2>&1; then
  systemctl is-active fail2ban || true
  fail2ban-client status sshd 2>/dev/null || echo "Jail [sshd] no activa."
else
  echo "Fail2Ban no instalado."
fi

echo ""
echo "[6/7] Contenedores Docker con puertos publicados"
if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
  DOCKER_PORTS="$(docker ps --format '  {{.Names}}\t{{.Ports}}' | grep -E '->' || true)"
  if [[ -n "${DOCKER_PORTS}" ]]; then
    echo "${DOCKER_PORTS}"
  else
    echo "  Ningun contenedor publicando puertos."
  fi
else
  echo "  Docker no instalado o daemon inactivo."
fi

echo ""
echo "[7/7] Parametros sysctl de red y kernel"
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
echo "Diagnostico completado."
