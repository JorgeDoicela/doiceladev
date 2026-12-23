# AGENTS.md — DoicelaDev Hands-On Companion Repository

This file is the authoritative engineering manual for AI agents working in `JorgeDoicela/doiceladev`.

## 1. Repository Purpose & Ecosystem Alignment

* **Role:** Practical companion repository for [DoicelaDev](https://doiceladev.jorgedoicela.com) by Jorge Doicela (`JorgeDoicela/jorge_doicela` hosts the full-stack web portal with `es`/`en` JSON corpus and Markdown drafts).
* **Division of responsibility:**
  * **Web portal (`doiceladev.jorgedoicela.com`):** Full theoretical articles, diagrams, videos, and SEO.
  * **This repo (`JorgeDoicela/doiceladev`):** Complete, richly commented hands-on guides, reproducible configs, Docker lab demos, and read-only diagnostic/verification scripts.

## 2. Mandatory Architecture: Dual-Tree Bilingual Mirror (`en/` + `es/` + `i18n-manifest.json`)

1. **Pure Language Separation (Zero Duplication):**
   * Root `README.md` and `CONTRIBUTING.md` are **100% pure English**; root `README.es.md` and `CONTRIBUTING.es.md` are their **100% pure Spanish** mirrors. Do **not** duplicate them inside `en/` or `es/`.
   * `en/` contains **100% pure English** content (localized module/publication slugs, `README.md`, rich config comments, Docker comments, and script CLI output).
   * `es/` contains **100% pure Spanish** content (localized module/publication slugs, `README.md`, rich config comments, Docker comments, and script CLI output).
   * Never mix `[EN]/[ES]` comments or bilingual prose inside the same file.
   * Every paired Markdown file must start on line 1 with a clean, minimal language switcher pointing to its exact mirror peer (no mixed prefixes like `Language / Idioma:`):
     * English files: `> **English** | [Español](<relative-path-to-es>)`
     * Spanish files: `> [English](<relative-path-to-en>) | **Español**`
2. **Slug Convention & Manifest Registration (`i18n-manifest.json`):**
   * Every top-level doc, module, shared guide, and publication pair (`en` ↔ `es`) MUST be registered in root [`i18n-manifest.json`](../i18n-manifest.json) with unique `id` values.
   * **Publication folder slugs:**
     * `es/<es-module>/<portal-slug>/` MUST match the exact article slug on `doiceladev.jorgedoicela.com` (1:1 traceability for Spanish readers).
     * `en/<en-module>/<english-slug>/` MUST use a clean, natural English slug (never Spanish words inside `en/`).
     * Both link to the web article through `"portal_slug"` in `i18n-manifest.json` and reference that `portal_slug` in both `README.md` files.
3. **Standard Technical Filenames & Exact Directive Parity:**
   * Keep internal folder names (`configs/`, `docker/`, `scripts/`) and Linux/tool filenames (`99-hardening.conf`, `jail.local`, `ufw-before-rules.snippet`, `docker-compose.secure.yml`, `diagnose.sh`, `verify.sh`, `audit-nmap.sh`) identical in both `en/` and `es/`.
   * Comments may be as extensive and educational as needed in each language, but **all non-comment technical directives** in `configs/` and `docker/` and all `check_sysctl` pairs in `scripts/verify.sh` MUST remain 100% identical between `en/` and `es/` (enforced automatically by CI).
4. **Editorial & Heading Standard:**
   * Sober, factual technical tone: **zero emojis** and **zero marketing language**.
   * Module `H1` headings must be clean titles without folder paths in backticks (e.g. `# Cybersecurity`, `# Ciberseguridad`, not `# Cybersecurity (\`en/cybersecurity/\`)`).
   * **English headings:** Title Case (`Infrastructure & Cloud`, `Security & Hardening`).
   * **Spanish headings:** Sentence case (capitalize only the first word, proper nouns, and acronyms) and use `y` instead of `&` (`Infraestructura y Cloud`, `Seguridad y hardening`).

## 3. Technical & Security Non-Negotiables

* **No hacks or half-measures:** Fix root causes cleanly (`LC_ALL=C` in scripts, `--ctorigdstport` for `DOCKER-USER` post-DNAT, real Xmas flags `FIN,PSH,URG`, Dual-Stack IPv6 parity).
* **Shell scripts (`scripts/*.sh`):**
  * Must start with `#!/usr/bin/env bash`, `set -euo pipefail`, and `export LC_ALL=C` (even in `es/` scripts so OS command parsing is locale-independent while user-facing `echo` output is in Spanish).
  * Must be committed with executable permissions (`chmod +x`, mode `0755`).
  * Must pass `bash -n` and `shellcheck -S warning`.
  * `diagnose.sh` and `verify.sh` must remain **strictly read-only** (never modify system state or restart services).
* **Security hygiene:**
  * Zero real credentials, private keys, or committed `.env` files.
  * Use only RFC 5737 (`192.0.2.0/24`, `198.51.100.0/24`, `203.0.113.0/24`), RFC 3849 (`2001:db8::/32`), or RFC 1918 (`192.168.1.0/24`) example IPs and `example.com` domains.
* **Line endings:** Always `LF` (`.gitattributes`).

## 4. Automated Quality Gate (Run Before Every Commit)

Always run the repository validator before finishing any change:

```bash
./.github/scripts/validate-repo.sh
```

It verifies: `i18n-manifest.json` integrity and unique IDs, 1:1 file mirrors, language switchers, structural heading/code-block parity (`docs`, `shared_guides`, and `publications`), `portal_slug` references, non-comment directive parity in `configs/` and `docker/`, `check_sysctl` parity in `verify.sh`, shell syntax/permissions/`shellcheck`, Docker Compose schema, `LF` endings, security hygiene, and relative links. The same script runs automatically in GitHub Actions (`.github/workflows/ci.yml`) with `REQUIRE_SHELLCHECK=1`.

## 5. Available Workspace Skills (`.agents/skills/`)

* [`new-lab-guide`](skills/new-lab-guide/SKILL.md): Scaffold a new paired `en/` + `es/` lab, register it in `i18n-manifest.json`, and update catalogs.
* [`audit-lab-quality`](skills/audit-lab-quality/SKILL.md): Perform a deep technical, security, mirror-parity, and CI audit of any lab or the full repo.
* [`sync-bilingual-docs`](skills/sync-bilingual-docs/SKILL.md): Maintain strict 1:1 parity across `en/`, `es/`, `i18n-manifest.json`, and `JorgeDoicela/jorge_doicela`.
