#!/usr/bin/env bash
# Auditoria externa de puertos con Nmap (ejecutar desde una maquina distinta a la VM objetivo)
# Uso: sudo ./scripts/audit-nmap.sh <IP_DEL_SERVIDOR> [PUERTOS]
# Ejemplo: sudo ./scripts/audit-nmap.sh 192.168.1.50 22,80,443,3000,5432,8080

set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Uso: sudo $0 <IP_DEL_SERVIDOR> [PUERTOS]" >&2
  echo "Ejemplo: sudo $0 192.168.1.50 22,80,443,3000,5432,8080" >&2
  exit 1
fi

if [[ "${EUID}" -ne 0 ]]; then
  echo "[ERROR] El escaneo SYN (-sS) requiere privilegios de root (sudo)." >&2
  exit 1
fi

if ! command -v nmap >/dev/null 2>&1; then
  echo "[ERROR] nmap no esta instalado. Instalalo con: sudo apt install -y nmap" >&2
  exit 1
fi

TARGET_IP="$1"
PORTS="${2:-22,80,443,3000,5432,8080}"

echo "============================================================"
echo " AUDITORIA EXTERNA NMAP (SYN STEALTH)"
echo " Objetivo : ${TARGET_IP}"
echo " Puertos  : ${PORTS}"
echo "============================================================"
echo ""

nmap -sS -Pn -p "${PORTS}" "${TARGET_IP}"

echo ""
echo "Interpretacion esperada tras hardening con UFW (Default Deny):"
echo "  - filtered : DROP silencioso en Netfilter (optimo para puertos no publicos)"
echo "  - closed   : RST devuelto por el kernel (revela presencia del host)"
echo "  - open     : Solo aceptable en puertos autorizados explicitamente (ej. 22, 80, 443)"
