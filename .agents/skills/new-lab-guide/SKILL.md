---
name: new-lab-guide
description: Scaffold a new DoicelaDev hands-on lab publication in both en/ and es/ trees, register it in i18n-manifest.json, update module catalogs, and pass CI validation. Use whenever creating a new guide or lab in this repository.
---
# Skill: Scaffold a New DoicelaDev Lab Guide (`en/` + `es/`)

Use this procedure whenever adding a new publication to `JorgeDoicela/doiceladev`.

## 1. Confirm Module and Localized Slugs

* Check `modules` in `i18n-manifest.json` for exact `en/` and `es/` module directory names (e.g. `en/infrastructure` ↔ `es/infraestructura`).
* Apply the repository slug convention:
  * **Spanish (`es/`):** `es/<es-module>/<portal-slug>/` — MUST match the exact article slug on `doiceladev.jorgedoicela.com` (e.g. `firewall-linux-ufw-netfilter-seguridad-servidores`, `vpn-privada-wireguard-linux`).
  * **English (`en/`):** `en/<en-module>/<english-slug>/` — clean, natural English equivalent with zero Spanish words (e.g. `linux-firewall-ufw-netfilter-server-security`, `private-wireguard-vpn-linux`).
  * Both map to the web article through `"portal_slug"` in `i18n-manifest.json`.

## 2. Create Paired Mirror Folder Layout

Keep internal technical folders and filenames identical in both trees:

```text
en/<en-module>/<english-slug>/      es/<es-module>/<portal-slug>/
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
  * If `configs/99-hardening.conf` exists, maintain 100% sysctl key parity in both `diagnose.sh` and `verify.sh`, and identical `check_sysctl` key/value pairs between `en/` and `es/` `verify.sh`.
  * Set executable permissions immediately: `chmod +x en/.../scripts/*.sh es/.../scripts/*.sh`.
* **Security hygiene:** Only use RFC 5737 / RFC 3849 / RFC 1918 example IPs and `example.com`. Zero real credentials or `.env` files.

## 4. Author Mirror READMEs & Register in `i18n-manifest.json`

1. Start line 1 with the clean minimal language switcher (no `Language / Idioma:` prefix):
   * `en/.../README.md`: `> **English** | [Español](../../../es/<es-module>/<portal-slug>/README.md)`
   * `es/.../README.md`: `> [English](../../../en/<en-module>/<english-slug>/README.md) | **Español**`
2. Follow the editorial heading standard (zero emojis, sober technical tone):
   * **English:** Title Case (`Step-by-Step Hands-On Lab`, `Security & Hardening`).
   * **Spanish:** Sentence case and `y` instead of `&` (`Práctica paso a paso`, `Seguridad y hardening`).
3. Keep identical heading hierarchy and fenced code block counts across both READMEs, and link to the web article using the exact `portal_slug`.
4. Register the new pair under `"publications"` in root `i18n-manifest.json` with unique `id`, `portal_slug`, `en`, and `es` (plus optional `shared_guide`, `title`, `summary`, `cta_label`, and `shared_guide_label` in `{ en, es }` for the portal's automatic sidebar card).
5. Add the new publication row to both `en/<en-module>/README.md` and `es/<es-module>/README.md` (and update module status to `Active` / `Activo` in root `README.md` and `README.es.md` if needed).

## 5. Validate Before Finishing

```bash
./.github/scripts/validate-repo.sh
```
