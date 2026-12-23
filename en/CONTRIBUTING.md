> **Language / Idioma:** **English** | [Español](../es/CONTRIBUTING.md)

# Contributing Guide

Thank you for contributing to **DoicelaDev**. This repository uses a **Dual-Tree Mirror architecture (`en/` + `es/`)** registered in [`i18n-manifest.json`](../i18n-manifest.json) so English and Spanish readers each get a pure, native experience while CI enforces 100% technical parity.

---

## 1. Reporting an Issue

If you find a bug in a script, configuration file, or command, open an Issue including:

* Exact file path affected (e.g. `en/infrastructure/<slug>/scripts/verify.sh`).
* OS distribution and kernel version (`cat /etc/os-release` and `uname -sr`).
* Command executed and the full error output.

---

## 2. Submitting Improvements (Pull Requests)

1. Fork the repository and create a descriptive branch (`fix/ufw-verify-check`, `docs/lab-vm-notes`).
2. Follow the **Dual-Tree Mirror (`en/` ↔ `es/`)** standard:
   * Every publication must exist in both `en/<module>/<en-slug>/` and `es/<modulo>/<es-slug>/` and be registered in [`i18n-manifest.json`](../i18n-manifest.json).
   * Keep internal technical folder and filenames identical (`configs/`, `docker/`, `scripts/`, `99-hardening.conf`, `jail.local`, `diagnose.sh`, `verify.sh`, etc.).
   * Write rich, clear comments and CLI messages in pure English inside `en/` and pure Spanish inside `es/`.
   * Technical directives inside `configs/` and `docker/` must stay **100% identical** between `en/` and `es/` (enforced automatically by CI).
3. Preserve `LF` line endings across all files (`.gitattributes`).
4. Ensure all shell scripts have executable permissions (`chmod +x`), `set -euo pipefail`, and `export LC_ALL=C`.
5. Run the automated quality validator locally before pushing:
   ```bash
   ./.github/scripts/validate-repo.sh
   ```

---

## 3. Mandatory Security Rules

* **Zero real secrets or credentials:** Never commit private keys, API tokens, real passwords, or `.env` files.
* **Example IPs and domains only:** Use documentation ranges (RFC 5737: `192.0.2.0/24`, `198.51.100.0/24`, `203.0.113.0/24`, IPv6 `2001:db8::/32`, or RFC 1918 private subnets like `192.168.1.0/24`) and generic domains (`example.com`).
* **Read-only diagnostic and verification scripts:** `diagnose.sh` and `verify.sh` must never modify system configuration or restart services.
