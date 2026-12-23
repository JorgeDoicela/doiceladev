#!/usr/bin/env bash
# Automated repository quality & Dual-Tree Mirror (en/ + es/) parity validator
# Usage: ./.github/scripts/validate-repo.sh
# Environment variables:
#   REQUIRE_SHELLCHECK=1  Fail if shellcheck is not installed (enabled in CI)

set -euo pipefail
export LC_ALL=C

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "${REPO_ROOT}"

ERRORS=0

pass() { echo "[OK]   $1"; }
warn() { echo "[WARN] $1"; }
fail() { echo "[FAIL] $1" >&2; ERRORS=$((ERRORS + 1)); }

resolve_python() {
  local candidate
  for candidate in python3 python "${HOME}/AppData/Local/Python/bin/python3.exe" "${HOME}/AppData/Local/Python/bin/python.exe"; do
    if command -v "${candidate}" >/dev/null 2>&1 && "${candidate}" -c 'import sys' >/dev/null 2>&1; then
      echo "${candidate}"
      return 0
    fi
  done
  return 1
}

PYTHON_BIN=""
if PYTHON_BIN="$(resolve_python)"; then
  :
else
  PYTHON_BIN=""
fi

echo "============================================================"
echo " DOICELADEV REPOSITORY QUALITY VALIDATOR (EN / ES MIRROR)"
echo "============================================================"

# ------------------------------------------------------------
# 1. Dual-Tree Mirror (i18n-manifest.json) & Technical Parity
# ------------------------------------------------------------
echo ""
echo "[1/5] Checking i18n-manifest.json, mirror structure, and technical parity..."

if [[ -z "${PYTHON_BIN}" ]]; then
  fail "python3 is required to validate i18n-manifest.json and mirror parity"
else
  if ! "${PYTHON_BIN}" - <<'PY'
import glob
import json
import os
import re
import sys

errors = []

def err(msg):
    errors.append(msg)
    print(f"[FAIL] {msg}", file=sys.stderr)

if not os.path.isfile("i18n-manifest.json"):
    err("Missing i18n-manifest.json at repository root")
    sys.exit(1)

with open("i18n-manifest.json", encoding="utf-8") as fh:
    manifest = json.load(fh)

def check_cross_link(file_a, file_b):
    rel_to_b = os.path.relpath(file_b, os.path.dirname(file_a) or ".").replace("\\", "/")
    content_a = open(file_a, encoding="utf-8").read()
    if f"({rel_to_b})" not in content_a:
        err(f"Missing language switcher link ({rel_to_b}) in {file_a}")

def check_md_structure_parity(label, en_md, es_md):
    en_txt = open(en_md, encoding="utf-8").read()
    es_txt = open(es_md, encoding="utf-8").read()
    en_h = re.findall(r"^#{1,6}\s+", en_txt, re.M)
    es_h = re.findall(r"^#{1,6}\s+", es_txt, re.M)
    if en_h != es_h:
        err(f"Heading structure mismatch in '{label}': EN={len(en_h)} vs ES={len(es_h)}")
    en_c = len(re.findall(r"^```", en_txt, re.M))
    es_c = len(re.findall(r"^```", es_txt, re.M))
    if en_c != es_c:
        err(f"Code block count mismatch in '{label}': EN={en_c//2} vs ES={es_c//2}")

def check_unique_ids(section):
    seen = set()
    for item in manifest.get(section, []):
        item_id = item.get("id", "").strip()
        if not item_id:
            err(f"Empty or missing 'id' in i18n-manifest.json section '{section}'")
        elif item_id in seen:
            err(f"Duplicate id '{item_id}' in i18n-manifest.json section '{section}'")
        else:
            seen.add(item_id)

for sec in ("docs", "modules", "shared_guides", "publications"):
    check_unique_ids(sec)

# 1a. Top-level docs & shared guides
manifest_en_shared = set()
manifest_es_shared = set()
for section in ("docs", "shared_guides"):
    for item in manifest.get(section, []):
        en_f, es_f = item["en"], item["es"]
        if section == "shared_guides":
            manifest_en_shared.add(en_f)
            manifest_es_shared.add(es_f)
            sg_title = item.get("title")
            if sg_title is not None:
                if not isinstance(sg_title, dict) or not str(sg_title.get("en", "")).strip() or not str(sg_title.get("es", "")).strip():
                    err(f"Invalid 'title' in shared_guide '{item.get('id', en_f)}': must contain non-empty 'en' and 'es' strings")
        if not os.path.isfile(en_f):
            err(f"Missing {section} English file: {en_f}")
        if not os.path.isfile(es_f):
            err(f"Missing {section} Spanish file: {es_f}")
        if os.path.isfile(en_f) and os.path.isfile(es_f):
            check_cross_link(en_f, es_f)
            check_cross_link(es_f, en_f)
            check_md_structure_parity(f"{section}:{item.get('id', en_f)}", en_f, es_f)

for base, expected_set in (("en/shared", manifest_en_shared), ("es/compartido", manifest_es_shared)):
    if not os.path.isdir(base):
        continue
    for md_path in sorted(glob.glob(os.path.join(base, "**", "*.md"), recursive=True)):
        norm = md_path.replace("\\", "/")
        if os.path.basename(norm) == "README.md":
            continue
        if norm not in expected_set:
            err(f"Unregistered shared guide: {norm} (add to i18n-manifest.json)")

# 1b. Modules (every subdir of en/ and es/ must be registered)
manifest_en_mods = set()
manifest_es_mods = set()
for mod in manifest.get("modules", []):
    en_m, es_m = mod["en"], mod["es"]
    manifest_en_mods.add(en_m)
    manifest_es_mods.add(es_m)
    for d in (en_m, es_m):
        if not os.path.isdir(d):
            err(f"Missing module directory: {d}")
        elif not os.path.isfile(os.path.join(d, "README.md")):
            err(f"Missing module README.md: {d}/README.md")
    if os.path.isfile(os.path.join(en_m, "README.md")) and os.path.isfile(os.path.join(es_m, "README.md")):
        check_cross_link(os.path.join(en_m, "README.md"), os.path.join(es_m, "README.md"))
        check_cross_link(os.path.join(es_m, "README.md"), os.path.join(en_m, "README.md"))

actual_en_mods = {f"en/{d}" for d in os.listdir("en") if os.path.isdir(os.path.join("en", d))}
actual_es_mods = {f"es/{d}" for d in os.listdir("es") if os.path.isdir(os.path.join("es", d))}
for extra in sorted(actual_en_mods - manifest_en_mods):
    err(f"Unregistered module directory in en/: {extra} (add to i18n-manifest.json)")
for extra in sorted(actual_es_mods - manifest_es_mods):
    err(f"Unregistered module directory in es/: {extra} (add to i18n-manifest.json)")

# 1c. Publications (all content-module subdirs must be registered + 1:1 file mirror + directive parity)
manifest_en_pubs = set()
manifest_es_pubs = set()

def strip_comments(path):
    lines = []
    is_example = path.endswith(".example")
    with open(path, encoding="utf-8") as fh:
        for raw in fh:
            s = raw.strip()
            if not s or s.startswith("#"):
                continue
            if is_example and (s.startswith("title=") or s.startswith("description=")):
                continue
            lines.append(s)
    return lines

for pub in manifest.get("publications", []):
    en_p, es_p = pub["en"], pub["es"]
    manifest_en_pubs.add(en_p)
    manifest_es_pubs.add(es_p)
    if not os.path.isdir(en_p):
        err(f"Missing English publication directory: {en_p}")
        continue
    if not os.path.isdir(es_p):
        err(f"Missing Spanish publication directory: {es_p}")
        continue

    # 1:1 relative file list
    en_files = sorted(
        os.path.relpath(p, en_p).replace("\\", "/")
        for p in glob.glob(os.path.join(en_p, "**", "*"), recursive=True)
        if os.path.isfile(p)
    )
    es_files = sorted(
        os.path.relpath(p, es_p).replace("\\", "/")
        for p in glob.glob(os.path.join(es_p, "**", "*"), recursive=True)
        if os.path.isfile(p)
    )
    if en_files != es_files:
        only_en = sorted(set(en_files) - set(es_files))
        only_es = sorted(set(es_files) - set(en_files))
        err(f"File mirror mismatch for '{pub['id']}': only_in_en={only_en}, only_in_es={only_es}")
        continue

    # Cross-links, portal_slug reference, shared_guide reference, and structural parity on README.md
    en_rd = os.path.join(en_p, "README.md")
    es_rd = os.path.join(es_p, "README.md")
    portal_slug = pub.get("portal_slug", "").strip()
    if not portal_slug:
        err(f"Missing or empty 'portal_slug' for publication '{pub['id']}' in i18n-manifest.json")
    shared_guide_id = pub.get("shared_guide")
    if shared_guide_id is not None:
        valid_shared_ids = {g.get("id") for g in manifest.get("shared_guides", [])}
        if shared_guide_id not in valid_shared_ids:
            err(f"Unknown shared_guide '{shared_guide_id}' in publication '{pub['id']}' (i18n-manifest.json)")
    for localized_field in ("title", "summary", "cta_label", "shared_guide_label"):
        val = pub.get(localized_field)
        if val is not None:
            if not isinstance(val, dict) or not str(val.get("en", "")).strip() or not str(val.get("es", "")).strip():
                err(f"Invalid '{localized_field}' in publication '{pub['id']}': must contain non-empty 'en' and 'es' strings")
    if os.path.isfile(en_rd) and os.path.isfile(es_rd):
        check_cross_link(en_rd, es_rd)
        check_cross_link(es_rd, en_rd)
        check_md_structure_parity(pub["id"], en_rd, es_rd)
        if portal_slug:
            if portal_slug not in open(en_rd, encoding="utf-8").read():
                err(f"portal_slug '{portal_slug}' not referenced in {en_rd}")
            if portal_slug not in open(es_rd, encoding="utf-8").read():
                err(f"portal_slug '{portal_slug}' not referenced in {es_rd}")

    # Exact check_sysctl (key, expected) parity between EN and ES verify.sh
    en_ver = os.path.join(en_p, "scripts", "verify.sh")
    es_ver = os.path.join(es_p, "scripts", "verify.sh")
    if os.path.isfile(en_ver) and os.path.isfile(es_ver):
        sysctl_pat = re.compile(r'check_sysctl\s+"([^"]+)"\s+"([^"]+)"')
        en_checks = sysctl_pat.findall(open(en_ver, encoding="utf-8").read())
        es_checks = sysctl_pat.findall(open(es_ver, encoding="utf-8").read())
        if en_checks != es_checks:
            err(f"verify.sh check_sysctl parity mismatch in '{pub['id']}': EN vs ES keys/values differ")

    # Byte-exact technical directive parity in configs/ and docker/ (ignoring comments)
    for rel in en_files:
        if rel.startswith(("configs/", "docker/")):
            en_tech = strip_comments(os.path.join(en_p, rel))
            es_tech = strip_comments(os.path.join(es_p, rel))
            if en_tech != es_tech:
                err(f"Technical directive drift in '{pub['id']}' ({rel}): EN and ES non-comment lines differ")

# Check for unregistered publication directories
for mod in manifest.get("modules", []):
    if mod["id"] == "shared":
        continue
    for base, expected_set in ((mod["en"], manifest_en_pubs), (mod["es"], manifest_es_pubs)):
        if not os.path.isdir(base):
            continue
        for entry in sorted(os.listdir(base)):
            full = f"{base}/{entry}"
            if os.path.isdir(full) and full not in expected_set:
                err(f"Unregistered publication directory: {full} (add to i18n-manifest.json)")

if errors:
    sys.exit(1)
print("[OK]   i18n-manifest.json, 1:1 file mirrors, language switchers, and technical directive parity verified")
PY
  then
    ERRORS=$((ERRORS + 1))
  fi
fi

# ------------------------------------------------------------
# 2. Shell Scripts (syntax, shellcheck, permissions, strict mode)
# ------------------------------------------------------------
echo ""
echo "[2/5] Checking shell scripts..."

SHELLCHECK_AVAILABLE=0
if command -v shellcheck >/dev/null 2>&1; then
  SHELLCHECK_AVAILABLE=1
elif [[ "${REQUIRE_SHELLCHECK:-0}" == "1" ]]; then
  fail "shellcheck is required (REQUIRE_SHELLCHECK=1) but not installed"
else
  warn "shellcheck not installed locally; running bash -n and permission checks only"
fi

SCRIPT_COUNT=0
while IFS= read -r -d '' sh_file; do
  SCRIPT_COUNT=$((SCRIPT_COUNT + 1))

  if ! bash -n "${sh_file}"; then
    fail "Bash syntax error in ${sh_file}"
  fi

  if [[ ! -x "${sh_file}" ]]; then
    fail "Script is not executable (chmod +x required): ${sh_file}"
  fi

  if ! grep -Eq '^set -euo pipefail$' "${sh_file}"; then
    fail "Missing 'set -euo pipefail' in ${sh_file}"
  fi

  if ! grep -Eq '^export LC_ALL=C$' "${sh_file}"; then
    fail "Missing 'export LC_ALL=C' in ${sh_file}"
  fi

  if [[ "${SHELLCHECK_AVAILABLE}" -eq 1 ]]; then
    if ! shellcheck -S warning "${sh_file}"; then
      fail "shellcheck reported warnings/errors in ${sh_file}"
    fi
  fi
done < <(find . -path './.git' -prune -o -type f -name '*.sh' -print0 | sort -z)

pass "Checked ${SCRIPT_COUNT} shell script(s)"

# ------------------------------------------------------------
# 3. Docker Compose Manifests
# ------------------------------------------------------------
echo ""
echo "[3/5] Checking Docker Compose manifests..."

COMPOSE_COUNT=0
DOCKER_COMPOSE_OK=0
if command -v docker >/dev/null 2>&1 && docker compose version >/dev/null 2>&1; then
  DOCKER_COMPOSE_OK=1
fi

while IFS= read -r -d '' yml_file; do
  COMPOSE_COUNT=$((COMPOSE_COUNT + 1))
  if [[ "${DOCKER_COMPOSE_OK}" -eq 1 ]]; then
    if ! docker compose -f "${yml_file}" config --quiet; then
      fail "Invalid Docker Compose file: ${yml_file}"
    fi
  else
    warn "docker compose not available; skipping schema validation for ${yml_file}"
  fi
done < <(find . -path './.git' -prune -o -path '*/docker/*.yml' -type f -print0 | sort -z)

pass "Checked ${COMPOSE_COUNT} Docker Compose manifest(s)"

# ------------------------------------------------------------
# 4. Line Endings (LF), Security Hygiene & Relative Links
# ------------------------------------------------------------
echo ""
echo "[4/5] Checking LF line endings, security hygiene, and relative links..."

while IFS= read -r -d '' file; do
  if LC_ALL=C grep -Iq . "${file}" 2>/dev/null; then
    if grep -q $'\r' "${file}"; then
      fail "CRLF line ending detected in ${file}"
    fi
  fi
done < <(find . -path './.git' -prune -o -type f -print0 | sort -z)

while IFS= read -r -d '' env_file; do
  fail "Committed .env file detected (forbidden): ${env_file}"
done < <(find . -path './.git' -prune -o -type f \( -name '.env' -o \( -name '.env.*' ! -name '.env.example' \) \) -print0 2>/dev/null)

while IFS= read -r -d '' key_file; do
  [[ "${key_file}" == "./.github/scripts/validate-repo.sh" ]] && continue
  if grep -Eq 'BEGIN ([A-Z0-9]+ )?PRIVATE KEY' "${key_file}"; then
    fail "Potential private key detected in ${key_file}"
  fi
done < <(find . -path './.git' -prune -o -type f -print0 | sort -z)

if [[ -n "${PYTHON_BIN}" ]]; then
  if ! "${PYTHON_BIN}" - <<'PY'
import glob, os, re, sys

broken = []
for md in sorted(glob.glob("**/*.md", recursive=True)):
    if md.startswith(".git/"):
        continue
    text = open(md, encoding="utf-8").read()
    text_no_code = re.sub(r"```.*?```", "", text, flags=re.S)
    for m in re.finditer(r"\[[^\]]*\]\(([^)]+)\)", text_no_code):
        target = m.group(1).strip()
        if target.startswith(("http://", "https://", "mailto:", "#")):
            continue
        target_path = target.split("#", 1)[0]
        if not target_path:
            continue
        resolved = os.path.normpath(os.path.join(os.path.dirname(md), target_path))
        if not os.path.exists(resolved):
            broken.append((md, target))

if broken:
    for md, target in broken:
        print(f"[FAIL] Broken relative link in {md}: {target}", file=sys.stderr)
    sys.exit(1)
PY
  then
    ERRORS=$((ERRORS + 1))
  fi
fi

pass "Line endings, security hygiene, and relative link checks completed"

# ------------------------------------------------------------
# 5. Sysctl Hardening Parity (configs/99-hardening.conf <-> scripts)
# ------------------------------------------------------------
echo ""
echo "[5/5] Checking sysctl parity across hardening labs..."

SYSCTL_LABS=0
while IFS= read -r -d '' conf_file; do
  lab_dir="$(dirname "$(dirname "${conf_file}")")"
  diag="${lab_dir}/scripts/diagnose.sh"
  ver="${lab_dir}/scripts/verify.sh"
  [[ -f "${diag}" && -f "${ver}" ]] || continue
  SYSCTL_LABS=$((SYSCTL_LABS + 1))

  while IFS= read -r key; do
    [[ -n "${key}" ]] || continue
    grep -Fq "${key}" "${diag}" || fail "sysctl key '${key}' in ${conf_file} is missing from ${diag}"
    grep -Fq "${key}" "${ver}"  || fail "sysctl key '${key}' in ${conf_file} is missing from ${ver}"
  done < <(sed -nE 's/^-?([a-z0-9_.-]+)[[:space:]]*=.*/\1/p' "${conf_file}")
done < <(find . -path './.git' -prune -o -path '*/configs/99-hardening.conf' -type f -print0 | sort -z)

pass "Verified sysctl parity across ${SYSCTL_LABS} hardening lab(s)"

echo ""
echo "============================================================"
if [[ "${ERRORS}" -gt 0 ]]; then
  echo " VALIDATION FAILED (${ERRORS} error(s))" >&2
  echo "============================================================"
  exit 1
fi
echo " ALL CHECKS PASSED (0 errors)"
echo "============================================================"
