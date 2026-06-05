#!/usr/bin/env bash
# check.sh — verification harness for agents-md-templates.
# Run from anywhere: bash scripts/check.sh
#
# Checks: shell syntax, setup.sh dry-run + real run + idempotency in a temp
# project, JSON validity, the CLAUDE.md import bridge, and relative markdown links.
set -uo pipefail
cd "$(dirname "$0")/.."
ROOT=$(pwd)
fail=0
pass() { printf '  ok    %s\n' "$1"; }
bad()  { printf '  FAIL  %s\n' "$1"; fail=1; }

echo "agents-md-templates check  ($ROOT)"
echo

echo "[1] shell syntax"
if bash -n adapters/setup.sh; then pass "adapters/setup.sh parses"; else bad "adapters/setup.sh syntax error"; fi
if bash -n scripts/check.sh; then pass "scripts/check.sh parses"; else bad "scripts/check.sh syntax error"; fi

echo "[2] setup.sh behavior (temp project)"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
cp templates/generic.md "$TMP/AGENTS.md"
( cd "$TMP" && bash "$ROOT/adapters/setup.sh" --dry-run >/dev/null ) && pass "dry-run (pointer)" || bad "dry-run pointer"
( cd "$TMP" && bash "$ROOT/adapters/setup.sh" --dry-run --symlink >/dev/null ) && pass "dry-run (symlink)" || bad "dry-run symlink"
( cd "$TMP" && bash "$ROOT/adapters/setup.sh" >/dev/null )
if [ -f "$TMP/CLAUDE.md" ] && [ -f "$TMP/.gemini/settings.json" ] && [ -f "$TMP/.aider.conf.yml" ] && [ -f "$TMP/.github/copilot-instructions.md" ]; then
  pass "real run created all 4 bridges"
else
  bad "real run did not create all bridges"
fi
skips=$( cd "$TMP" && bash "$ROOT/adapters/setup.sh" | grep -c "skip" || true )
[ "$skips" = "4" ] && pass "idempotent re-run (4 skips)" || bad "idempotency: got $skips skips, want 4"

echo "[3] JSON validity"
for f in "$ROOT/adapters/gemini-settings.json" "$TMP/.gemini/settings.json"; do
  if python3 -c "import json,sys; json.load(open(sys.argv[1]))" "$f" 2>/dev/null; then
    pass "valid JSON: ${f#$ROOT/}"
  else
    bad "invalid JSON: $f"
  fi
done

echo "[4] CLAUDE.md import bridge"
head -1 "$TMP/CLAUDE.md" | grep -q "^@AGENTS.md" && pass "CLAUDE.md imports @AGENTS.md" || bad "CLAUDE.md missing @AGENTS.md import"

echo "[5] relative markdown links resolve"
: > "$TMP/.broken"
while IFS= read -r md; do
  grep -oE '\]\([^)]+\)' "$md" | sed -E 's/^\]\((.+)\)$/\1/' | while IFS= read -r tgt; do
    case "$tgt" in http*|mailto:*|\#*) continue ;; esac
    tgt="${tgt%%#*}"
    [ -z "$tgt" ] && continue
    dir=$(dirname "$md")
    if [ ! -e "$dir/$tgt" ] && [ ! -e "$ROOT/$tgt" ]; then
      printf '  FAIL  broken link in %s -> %s\n' "${md#./}" "$tgt"
      echo x >> "$TMP/.broken"
    fi
  done
done < <(find . -name '*.md' -not -path './.git/*')
[ -s "$TMP/.broken" ] && bad "broken relative markdown links (see above)" || pass "all relative links resolve"

echo
if [ "$fail" = 0 ]; then echo "ALL CHECKS PASSED"; else echo "CHECKS FAILED"; fi
exit $fail
