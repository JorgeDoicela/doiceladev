---
name: new-lab-guide
description: Scaffold a new DoicelaDev hands-on lab publication in both en/ and es/ trees, register it in i18n-manifest.json, update module catalogs, and pass CI validation. Use whenever creating a new guide or lab in this repository.
---
# Skill: Scaffold a New DoicelaDev Lab Guide (`en/` + `es/`)

Use this procedure whenever adding a new publication to `JorgeDoicela/doiceladev`.

## 1. Confirm Module and Localized Slugs

* Check `modules` in `i18n-manifest.json` for exact `en/` and `es/` module directory names (e.g. `en/infrastructure` ↔ `es/infraestructura`).
* Choose clean, localized folder slugs:
  * `en/<en-module>/<english-slug>/`
  * `es/<es-module>/<spanish-slug>/`

## 2. Create Paired Mirror Folder Layout

Keep internal technical folders and filenames identical in both trees:

```text
en/<en-module>/<english-slug>/      es/<es-module>/<spanish-slug>/
├── README.md                       ├── README.md
├── configs/                        ├── configs/
├── docker/                         ├── docker/
└── scripts/                        └── scripts/
```

## 3. Author Technical Assets in Both Languages

* **Configs & Docker:** Write rich, clear explanatory comments in English inside `en/` and in Spanish inside `es/`. Keep **every non-comment directive** 100% identical between both languages.
* **Shell scripts (`scripts/*.sh`):**
  * Use `#!/usr/bin/env bash`, `set -euo pipefail`, and `export LC_ALL=C` in **both** `en/` and `es/` scripts.
  * Write comments and user-facing `echo` output in pure English in `en/` and pure Spanish in `es/`.
  * `diagnose.sh` and `verify.sh` MUST be **strictly read-only**.
  * If `configs/99-hardening.conf` exists, maintain 100% sysctl key parity in both `diagnose.sh` and `verify.sh`.
  * Set executable permissions immediately: `chmod +x en/.../scripts/*.sh es/.../scripts/*.sh`.
* **Security hygiene:** Only use RFC 5737 / RFC 3849 / RFC 1918 example IPs and `example.com`.

## 4. Author Mirror READMEs & Register in `i18n-manifest.json`

1. Start `en/.../README.md` with a relative language switcher pointing to `es/.../README.md` and vice versa.
2. Keep identical heading structure and fenced code block counts across both READMEs.
3. Register the new pair under `"publications"` in root `i18n-manifest.json`.
4. Add the new publication row to both `en/<en-module>/README.md` and `es/<es-module>/README.md` (and update module status to `Active` / `Activo` in root `README.md` and `README.es.md` if needed).

## 5. Validate Before Finishing

```bash
./.github/scripts/validate-repo.sh
```
