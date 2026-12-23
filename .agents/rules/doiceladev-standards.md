---
trigger: always_on
---
# DoicelaDev Repository Standards (Dual-Tree Bilingual Mirror)

When editing files in `JorgeDoicela/doiceladev`, always enforce:

1. **Dual-Tree Separation (`en/` + `es/`):** Keep `en/` 100% English (docs, config comments, Docker comments, script output) and `es/` 100% Spanish. Register every module, shared guide, and publication pair in `i18n-manifest.json`.
2. **Exact Technical Parity:** Keep internal technical folder/filenames (`configs/`, `docker/`, `scripts/`, `99-hardening.conf`, `jail.local`, etc.) identical across `en/` and `es/`. All non-comment technical directives in `configs/` and `docker/` must match 100% between both languages.
3. **Shell Script Discipline:** Every `.sh` file in both `en/` and `es/` must use `#!/usr/bin/env bash`, `set -euo pipefail`, `export LC_ALL=C`, executable mode (`0755`), and pass `bash -n` and `shellcheck -S warning`. Keep `diagnose.sh` and `verify.sh` strictly read-only.
4. **Security Hygiene:** Never commit secrets, private keys, or `.env` files. Use only RFC 5737 / RFC 3849 / RFC 1918 example IPs and `example.com`.
5. **Mandatory Validation:** Run `./.github/scripts/validate-repo.sh` before reporting any task complete.
