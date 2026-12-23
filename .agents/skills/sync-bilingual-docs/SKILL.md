---
name: sync-bilingual-docs
description: Maintain strict 1:1 parity across en/, es/, i18n-manifest.json, and the web portal corpus in JorgeDoicela/jorge_doicela. Use when updating documentation, configs, scripts, or syncing articles between repos.
---
# Skill: Sync Dual-Tree Mirror (`en/` ↔ `es/`) & Web Portal Parity

Use this procedure whenever updating content in `JorgeDoicela/doiceladev` or checking consistency against the DoicelaDev web portal (`JorgeDoicela/jorge_doicela`).

## 1. Local Dual-Tree Mirror Parity Rules

1. Never edit a technical directive, command, or flag in `en/` without applying the exact same technical change in `es/` (and vice versa).
2. Keep `i18n-manifest.json` updated whenever adding, moving, or renaming any module, shared guide, or publication.
3. Verify every language switcher link at the top of `en/` and `es/` Markdown files resolves cleanly to its peer.

## 2. Cross-Repo Parity Check with `JorgeDoicela/jorge_doicela`

When a technical command or config changes in this repo, inspect the corresponding corpus entry in the web portal repository using `gh` (read-only unless explicitly asked to edit that repo):

```bash
gh api "repos/JorgeDoicela/jorge_doicela/contents/backend/src/doiceladev/corpus/<module>.json?ref=main" \
  --jq .content | base64 -d
```

Verify that both `language: "en"` and `language: "es"` entries in `corpus/<module>.json` (note: the `cybersecurity` module maps to `corpus/security.json`) and matching drafts under `frontend/web/src/app/(doiceladev)/entities/<module>/drafts/` reflect the exact same corrected commands, flags, and config snippets.

## 3. Validate

```bash
./.github/scripts/validate-repo.sh
```
