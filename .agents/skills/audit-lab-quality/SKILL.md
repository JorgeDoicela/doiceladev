---
name: audit-lab-quality
description: Perform a deep technical, security, mirror-parity, and CI quality audit of any hands-on lab or the entire DoicelaDev repository. Use before publishing, merging PRs, or refactoring existing labs.
---
# Skill: Audit DoicelaDev Lab Quality

Use this procedure to audit a lab thoroughly across both `en/` and `es/` trees with zero hacks or overlooked edge cases.

## 1. Run Automated Quality Gate First

```bash
./.github/scripts/validate-repo.sh
```

If `shellcheck` is installed, run in strict CI mode:

```bash
REQUIRE_SHELLCHECK=1 ./.github/scripts/validate-repo.sh
```

Fix every `[FAIL]` before proceeding.

## 2. Deep Technical & Editorial Review Checklist

Inspect both `en/` and `es/` copies for real-world Linux/infra accuracy and repository standards:

* **Mirror, Slug & Editorial Parity:**
  * Confirm root `README.md`/`CONTRIBUTING.md` (EN) and `README.es.md`/`CONTRIBUTING.es.md` (ES) have no duplicates inside `en/` or `es/`.
  * Confirm every publication pair is registered in `i18n-manifest.json` with unique `id` and valid `portal_slug` referenced in both `README.md` files (`es/` folder matches `portal_slug`; `en/` folder is clean English).
  * Confirm identical relative files, heading hierarchy, code block counts, and non-comment technical directives.
  * Confirm clean minimal language switchers (`> **English** | [Español](...)` / `> [English](...) | **Español**`), zero language leaks, zero emojis, no folder paths in module `H1` headings, Title Case in EN, and Sentence case + `y` in ES.
* **Netfilter / Firewall (`ufw`, `iptables`, `nftables`):**
  * Verify `DOCKER-USER` rules account for post-DNAT (`-m conntrack --ctorigdstport`) rather than assuming `--dport` equals the host port.
  * Verify anti-scan TCP flag rules match actual scanner behavior (e.g. Nmap `-sX` is `FIN,PSH,URG`, not `ALL ALL`) and cover both IPv4 (`before.rules`) and IPv6 (`before6.rules`).
* **Kernel & `sysctl`:**
  * Check for interactions with `/etc/ufw/sysctl.conf` on `ufw reload`.
  * Check kernel module load ordering (e.g. `nf_conntrack` via `/etc/modules-load.d/` or leading `-`).
  * Verify 100% parity between `configs/99-hardening.conf`, `scripts/diagnose.sh`, and `scripts/verify.sh` (including identical `check_sysctl` key/value pairs) in **both** `en/` and `es/`.
* **Shell Scripts & Commands in READMEs:**
  * Check `LC_ALL=C` in both `en/` and `es/` scripts so localized VMs never cause false `[FAIL]` results.
  * Check `grep` calls for unescaped brackets (use `grep -F` for literal strings like `[UFW BLOCK]`).
  * Confirm `diagnose.sh` and `verify.sh` perform zero mutations.
* **Docker Compose:**
  * Confirm secure examples bind internal ports to `127.0.0.1` and avoid hardcoded production credentials.

## 3. Report & Remediate

Categorize findings into **P0 (Technical Bugs)**, **P1 (Hardening & Parity)**, and **P2 (DX & Polish)**. Apply fixes to **both** `en/` and `es/` simultaneously and re-run `./.github/scripts/validate-repo.sh`.
