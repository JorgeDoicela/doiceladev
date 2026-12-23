# AGENTS.md — DoicelaDev Hands-On Companion Repository

This file is the authoritative engineering manual for AI agents working in `JorgeDoicela/doiceladev`.

## 1. Repository Purpose & Ecosystem Alignment

* **Role:** Practical companion repository for [DoicelaDev](https://doiceladev.jorgedoicela.com) by Jorge Doicela (`JorgeDoicela/jorge_doicela` hosts the full-stack web portal with `es`/`en` JSON corpus and Markdown drafts).
* **Division of responsibility:**
  * **Web portal (`doiceladev.jorgedoicela.com`):** Full theoretical articles, diagrams, and videos.
  * **This repo (`JorgeDoicela/doiceladev`):** Complete, richly commented hands-on guides, reproducible configs, Docker lab demos, and read-only diagnostic/verification scripts.

## 2. Mandatory Architecture: Dual-Tree Bilingual Mirror (`en/` + `es/` + `i18n-manifest.json`)

1. **Pure Language Separation:**
   * Root `README.md` and `CONTRIBUTING.md` are **100% pure English**; root `README.es.md` and `CONTRIBUTING.es.md` are their **100% pure Spanish** mirrors.
   * `en/` contains **100% pure English** content (localized module/publication slugs, `README.md`, rich config comments, Docker comments, and script CLI output).
   * `es/` contains **100% pure Spanish** content (localized module/publication slugs, `README.md`, rich config comments, Docker comments, and script CLI output).
   * Never mix `[EN]/[ES]` comments or bilingual prose inside the same file.
2. **Manifest Registration (`i18n-manifest.json`):**
   * Every module, shared guide, and publication pair (`en` ↔ `es`) MUST be registered in root [`i18n-manifest.json`](../i18n-manifest.json).
   * Every paired Markdown file must start with a language switcher link pointing to its exact mirror peer.
3. **Standard Technical Filenames & Exact Directive Parity:**
   * Keep internal folder names (`configs/`, `docker/`, `scripts/`) and Linux/tool filenames (`99-hardening.conf`, `jail.local`, `ufw-before-rules.snippet`, `docker-compose.secure.yml`, `diagnose.sh`, `verify.sh`, `audit-nmap.sh`) identical in both `en/` and `es/`.
   * Comments may be as extensive and educational as needed in each language, but **all non-comment technical directives** in `configs/` and `docker/` MUST remain 100% identical between `en/` and `es/` (enforced automatically by CI).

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

The same script runs automatically in GitHub Actions (`.github/workflows/ci.yml`) with `REQUIRE_SHELLCHECK=1`.

## 5. Available Workspace Skills (`.agents/skills/`)

* [`new-lab-guide`](skills/new-lab-guide/SKILL.md): Scaffold a new paired `en/` + `es/` lab, register it in `i18n-manifest.json`, and update catalogs.
* [`audit-lab-quality`](skills/audit-lab-quality/SKILL.md): Perform a deep technical, security, mirror-parity, and CI audit of any lab or the full repo.
* [`sync-bilingual-docs`](skills/sync-bilingual-docs/SKILL.md): Maintain strict 1:1 parity across `en/`, `es/`, `i18n-manifest.json`, and `JorgeDoicela/jorge_doicela`.
