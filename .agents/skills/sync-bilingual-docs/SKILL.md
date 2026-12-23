---
name: sync-bilingual-docs
description: Maintain strict 1:1 parity across en/, es/, i18n-manifest.json, and the web portal corpus in JorgeDoicela/jorge_doicela. Use when updating documentation, configs, scripts, or syncing articles between repos.
---
# Skill: Sync Dual-Tree Mirror (`en/` ↔ `es/`) & Web Portal Parity

Use this procedure whenever updating content in `JorgeDoicela/doiceladev` or checking consistency against the DoicelaDev web portal (`JorgeDoicela/jorge_doicela`).

## 1. Local Dual-Tree Mirror Parity Rules

1. Never edit a technical directive, command, `check_sysctl` expectation, or flag in `en/` without applying the exact same technical change in `es/` (and vice versa).
2. Keep `i18n-manifest.json` updated whenever adding, moving, or renaming any top-level doc, module, shared guide, or publication.
3. Keep root `README.md` ↔ `README.es.md` and `CONTRIBUTING.md` ↔ `CONTRIBUTING.es.md` synchronized (never duplicate them inside `en/` or `es/`).
4. Verify every language switcher link on line 1 of `en/` and `es/` Markdown files resolves cleanly to its peer.

## 2. Cross-Repo Parity Check with `JorgeDoicela/jorge_doicela`

When a technical command or config changes in this repo, inspect the corresponding corpus entry in the web portal repository (read-only unless explicitly asked to edit that repo):

```bash
gh api "repos/JorgeDoicela/jorge_doicela/contents/backend/src/doiceladev/corpus/<module>.json?ref=main" \
  --jq .content | base64 -d
```

* Verify that both `language: "en"` and `language: "es"` entries in `corpus/<module>.json` (note: the `cybersecurity` module maps to `corpus/security.json`) and matching drafts under `frontend/web/src/app/(doiceladev)/entities/<module>/drafts/` reflect the exact same corrected commands, flags, and config snippets.
* **Automatic portal linking via `i18n-manifest.json` (Single Source of Truth):**
  * Do **not** hardcode GitHub lab URLs inside `jorge_doicela` Markdown drafts or `corpus/*.json`.
  * The web portal (`shared/lib/companionRepo.ts` + `CompanionLabSidebarCard.tsx`) automatically fetches `https://raw.githubusercontent.com/JorgeDoicela/doiceladev/main/i18n-manifest.json` (revalidated hourly), matches `article.slug === pub.portal_slug`, and renders the localized sidebar card pointing to `en/<en-module>/<english-slug>` (or `README.md`) in English and `es/<es-module>/<portal-slug>` (or `README.es.md`) in Spanish across all 8 modules.
  * Therefore, registering a new publication with its exact `portal_slug` in `i18n-manifest.json` and pushing to `main` is sufficient for the portal to link it automatically.

## 3. Validate

```bash
./.github/scripts/validate-repo.sh
```
