#!/usr/bin/env bash
# setup.sh — wire a single AGENTS.md into every coding agent you use.
#
# Run this from your PROJECT ROOT (the directory that contains AGENTS.md):
#
#   bash setup.sh              # create pointer files (committable, cross-platform)
#   bash setup.sh --symlink    # symlink CLAUDE.md -> AGENTS.md instead of a pointer
#   bash setup.sh --dry-run    # show what would happen, write nothing
#   bash setup.sh --force      # overwrite existing bridge files (backs up to *.bak)
#
# Idempotent: re-running is safe. Existing files are left alone unless --force.
# AGENTS.md stays the single source of truth; every other file just points at it.

set -euo pipefail

DRY=0; SYMLINK=0; FORCE=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY=1 ;;
    --symlink) SYMLINK=1 ;;
    --force)   FORCE=1 ;;
    -h|--help)
      cat <<'USAGE'
setup.sh — wire a single AGENTS.md into every coding agent you use.

Run from your PROJECT ROOT (the directory that contains AGENTS.md):

  bash setup.sh            create pointer files (committable, cross-platform)
  bash setup.sh --symlink  symlink CLAUDE.md -> AGENTS.md instead of a pointer
  bash setup.sh --dry-run  show what would happen, write nothing
  bash setup.sh --force    overwrite existing bridge files (backs them up to *.bak)
  bash setup.sh --help     show this help

Idempotent: re-running is safe. Existing files are left alone unless --force.
AGENTS.md stays the single source of truth; every other file just points at it.
USAGE
      exit 0 ;;
    *) echo "unknown flag: $arg (try --help)" >&2; exit 2 ;;
  esac
done

say() { printf '%s\n' "$*"; }

[ -f AGENTS.md ] || {
  echo "ERROR: no AGENTS.md in $(pwd)." >&2
  echo "       cd to your project root, or copy a template here first:" >&2
  echo "       curl -fsSL https://raw.githubusercontent.com/abhishekray07/agents-md-templates/main/templates/generic.md -o AGENTS.md" >&2
  exit 1
}

say "AGENTS.md found in $(pwd)"
[ "$DRY" = 1 ] && say "(dry run — nothing will be written)"
say ""

write_file() { # $1=path  $2=content
  local path="$1" content="$2"
  if [ -e "$path" ] && [ "$FORCE" != 1 ]; then
    say "  skip    $path (exists — use --force to overwrite)"; return
  fi
  if [ "$DRY" = 1 ]; then
    if [ -e "$path" ]; then say "  overwrite $path (backup -> $path.bak)"; else say "  create  $path"; fi
    return
  fi
  mkdir -p "$(dirname "$path")"
  if [ -e "$path" ]; then
    cp -p "$path" "$path.bak"
    printf '%s\n' "$content" > "$path"
    say "  overwrite $path (backup -> $path.bak)"
  else
    printf '%s\n' "$content" > "$path"
    say "  create  $path"
  fi
}

# Claude Code reads CLAUDE.md, NOT AGENTS.md. Bridge with an @import (or a symlink).
if [ "$SYMLINK" = 1 ]; then
  if [ -e CLAUDE.md ] && [ "$FORCE" != 1 ]; then
    say "  skip    CLAUDE.md (exists — use --force)"
  elif [ "$DRY" = 1 ]; then
    say "  link    CLAUDE.md -> AGENTS.md"
  else
    if [ -e CLAUDE.md ] && [ ! -L CLAUDE.md ]; then cp -p CLAUDE.md CLAUDE.md.bak; say "  (backup -> CLAUDE.md.bak)"; fi
    ln -sf AGENTS.md CLAUDE.md; say "  link    CLAUDE.md -> AGENTS.md"
  fi
else
  write_file "CLAUDE.md" "@AGENTS.md

# Claude Code
<!-- Add Claude-specific instructions below this line, if any. -->"
fi

# Gemini CLI — point its context filename at AGENTS.md.
write_file ".gemini/settings.json" '{
  "context": { "fileName": "AGENTS.md" }
}'

# Aider — load AGENTS.md as conventions on every run.
write_file ".aider.conf.yml" "read: AGENTS.md"

# GitHub Copilot — stub that points at AGENTS.md (Copilot does not @import).
write_file ".github/copilot-instructions.md" "# Copilot instructions

Follow the repository's \`AGENTS.md\` at the project root. It is the single
source of truth for build and test commands, project structure, and conventions.

<!-- Tool-only extras: add path-scoped rules in .github/instructions/*.instructions.md -->"

say ""
say "Native AGENTS.md — no bridge needed:"
say "  Codex · Cursor · Windsurf · Zed · Amp · opencode · Jules · Devin · goose · Warp · RooCode · Kilo Code"
say ""
say "Optional:"
say "  Codex local overrides -> cp adapters/AGENTS.override.md.example AGENTS.override.md   (gitignored)"
say "  Cursor scoped rules   -> see adapters/cursor/*.mdc"
say ""
say "Done. Start your agent and confirm it loaded the file:"
say "  Claude Code -> /memory     Gemini CLI -> /memory show     Codex -> it reads AGENTS.md automatically"
