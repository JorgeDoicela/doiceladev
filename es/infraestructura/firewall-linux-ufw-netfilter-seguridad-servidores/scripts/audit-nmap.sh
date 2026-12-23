#!/usr/bin/env bash
# Auditoria externa de puertos con Nmap (ejecutar desde una maquina distinta a la VM objetivo)
# AVISO: Usar exclusivamente sobre servidores propios o con autorizacion explicita.
#
# Uso:
#   sudo ./scripts/audit-nmap.sh [--anti-scan] <IP_DEL_SERVIDOR> [PUERTOS]
# Ejemplos:
#   sudo ./scripts/audit-nmap.sh 192.168.1.50
#   sudo ./scripts/audit-nmap.sh --anti-scan 192.168.1.50 22,80,443,3000,5432,8080
#   sudo ./scripts/audit-nmap.sh 2001:db8::50 22,80,443

set -euo pipefail
export LC_ALL=C

usage() {
  echo "Uso: sudo $0 [--anti-scan] <IP_DEL_SERVIDOR> [PUERTOS]" >&2
  echo "Opciones:" >&2
  echo "  --anti-scan  Ejecuta ademas pruebas NULL (-sN) y Xmas (-sX) para validar before.rules" >&2
  echo "  -h, --help   Muestra esta ayuda" >&2
  echo "Ejemplo: sudo $0 --anti-scan 192.168.1.50 22,80,443,3000,5432,8080" >&2
}

RUN_ANTISCAN=0
POSITIONAL=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --anti-scan)
      RUN_ANTISCAN=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    -*)
      echo "[ERROR] Opcion desconocida: $1" >&2
      usage
      exit 1
      ;;
    *)
      POSITIONAL+=("$1")
      shift
      ;;
  esac
done

if [[ ${#POSITIONAL[@]} -lt 1 || ${#POSITIONAL[@]} -gt 2 ]]; then
  usage
  exit 1
fi

if [[ "${EUID}" -ne 0 ]]; then
  echo "[ERROR] Los escaneos SYN (-sS), NULL (-sN) y Xmas (-sX) requieren privilegios de root (sudo)." >&2
  exit 1
fi

if ! command -v nmap >/dev/null 2>&1; then
  echo "[ERROR] nmap no esta instalado. Instalalo con: sudo apt install -y nmap" >&2
  exit 1
fi

TARGET_IP="${POSITIONAL[0]}"
PORTS="${POSITIONAL[1]:-22,80,443,3000,5432,8080}"

NMAP_COMMON_ARGS=(-Pn --reason -p "${PORTS}")
IP_FAMILY="IPv4"
if [[ "${TARGET_IP}" == *:* ]]; then
  NMAP_COMMON_ARGS+=(-6)
  IP_FAMILY="IPv6"
fi

echo "============================================================"
echo " AUDITORIA EXTERNA NMAP (SYN STEALTH)"
echo " Objetivo : ${TARGET_IP} (${IP_FAMILY})"
echo " Puertos  : ${PORTS}"
echo "============================================================"
echo ""

nmap -sS "${NMAP_COMMON_ARGS[@]}" "${TARGET_IP}"

if [[ "${RUN_ANTISCAN}" -eq 1 ]]; then
  echo ""
  echo "------------------------------------------------------------"
  echo " PRUEBA ANTI-SCAN 1/2: Nmap NULL Scan (-sN)"
  echo "------------------------------------------------------------"
  nmap -sN "${NMAP_COMMON_ARGS[@]}" "${TARGET_IP}"

  echo ""
  echo "------------------------------------------------------------"
  echo " PRUEBA ANTI-SCAN 2/2: Nmap Xmas Scan (-sX: FIN,PSH,URG)"
  echo "------------------------------------------------------------"
  nmap -sX "${NMAP_COMMON_ARGS[@]}" "${TARGET_IP}"
fi

echo ""
echo "Interpretacion esperada tras hardening con UFW (Default Deny + before.rules):"
echo "  - filtered (no-response) : DROP silencioso en Netfilter (optimo para puertos no publicos)"
echo "  - closed   (reset)       : RST devuelto por el kernel (revela presencia del host)"
echo "  - open     (syn-ack)     : Solo aceptable en puertos autorizados explicitamente (ej. 22, 80, 443)"
if [[ "${RUN_ANTISCAN}" -eq 1 ]]; then
  echo "  - open|filtered (-sN/-sX): Paquetes NULL/Xmas descartados silenciosamente por before.rules"
fi
