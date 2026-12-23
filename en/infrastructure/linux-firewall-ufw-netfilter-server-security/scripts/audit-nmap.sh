#!/usr/bin/env bash
# External port audit with Nmap (run from a different machine than the target VM)
# NOTICE: Run exclusively against servers you own or have explicit authorization to test.
#
# Usage:
#   sudo ./scripts/audit-nmap.sh [--anti-scan] <SERVER_IP> [PORTS]
# Examples:
#   sudo ./scripts/audit-nmap.sh 192.168.1.50
#   sudo ./scripts/audit-nmap.sh --anti-scan 192.168.1.50 22,80,443,3000,5432,8080
#   sudo ./scripts/audit-nmap.sh 2001:db8::50 22,80,443

set -euo pipefail
export LC_ALL=C

usage() {
  echo "Usage: sudo $0 [--anti-scan] <SERVER_IP> [PORTS]" >&2
  echo "Options:" >&2
  echo "  --anti-scan  Also run NULL (-sN) and Xmas (-sX) scans to validate before.rules" >&2
  echo "  -h, --help   Show this help message" >&2
  echo "Example: sudo $0 --anti-scan 192.168.1.50 22,80,443,3000,5432,8080" >&2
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
      echo "[ERROR] Unknown option: $1" >&2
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
  echo "[ERROR] SYN (-sS), NULL (-sN), and Xmas (-sX) scans require root privileges (sudo)." >&2
  exit 1
fi

if ! command -v nmap >/dev/null 2>&1; then
  echo "[ERROR] nmap is not installed. Install it with: sudo apt install -y nmap" >&2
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
echo " EXTERNAL NMAP AUDIT (SYN STEALTH)"
echo " Target : ${TARGET_IP} (${IP_FAMILY})"
echo " Ports  : ${PORTS}"
echo "============================================================"
echo ""

nmap -sS "${NMAP_COMMON_ARGS[@]}" "${TARGET_IP}"

if [[ "${RUN_ANTISCAN}" -eq 1 ]]; then
  echo ""
  echo "------------------------------------------------------------"
  echo " ANTI-SCAN TEST 1/2: Nmap NULL Scan (-sN)"
  echo "------------------------------------------------------------"
  nmap -sN "${NMAP_COMMON_ARGS[@]}" "${TARGET_IP}"

  echo ""
  echo "------------------------------------------------------------"
  echo " ANTI-SCAN TEST 2/2: Nmap Xmas Scan (-sX: FIN,PSH,URG)"
  echo "------------------------------------------------------------"
  nmap -sX "${NMAP_COMMON_ARGS[@]}" "${TARGET_IP}"
fi

echo ""
echo "Expected interpretation after UFW hardening (Default Deny + before.rules):"
echo "  - filtered (no-response) : Silent DROP in Netfilter (optimal for non-public ports)"
echo "  - closed   (reset)       : RST returned by kernel (reveals host presence)"
echo "  - open     (syn-ack)     : Acceptable only on explicitly allowed ports (e.g. 22, 80, 443)"
if [[ "${RUN_ANTISCAN}" -eq 1 ]]; then
  echo "  - open|filtered (-sN/-sX): NULL/Xmas packets silently dropped by before.rules"
fi
