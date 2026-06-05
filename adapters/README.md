# Adapters

One `AGENTS.md` at your project root. These adapters point every other tool at
it, so you write instructions once and every agent reads the same thing.

**The rule:** `AGENTS.md` is the source of truth. Adapters *reference* it — they
never copy it. The only thing that belongs in a tool-specific file is something
that tool can do and the standard can't (Cursor's scoped `.mdc` activation,
Copilot's glob instructions, a Claude-only note).

## Just run the script

From your project root (where `AGENTS.md` lives):

```bash
bash setup.sh            # pointer files — committable, cross-platform
bash setup.sh --symlink  # symlink CLAUDE.md -> AGENTS.md instead
bash setup.sh --dry-run  # preview, write nothing
```

## What it wires up

| Tool | Reads natively? | Bridge the script creates |
|------|----------------|---------------------------|
| Codex, Cursor, Windsurf, Zed, Amp, opencode, Jules, Devin | ✅ `AGENTS.md` | nothing — it just works |
| **Claude Code** | ❌ reads `CLAUDE.md` | `CLAUDE.md` with `@AGENTS.md` (or a symlink) |
| **Gemini CLI** | ❌ reads `GEMINI.md` | `.gemini/settings.json` → `context.fileName: AGENTS.md` |
| **Aider** | ⚙️ configurable | `.aider.conf.yml` → `read: AGENTS.md` |
| **GitHub Copilot** | ⚙️ partial | `.github/copilot-instructions.md` stub → "follow AGENTS.md" |

See [`../compatibility.md`](../compatibility.md) for the full matrix, size caps, and sources.

## Files in this folder

- `setup.sh` — the bridge generator (run this)
- `CLAUDE.md` — reference example of the Claude Code import bridge
- `gemini-settings.json` — reference example for `.gemini/settings.json`
- `.aider.conf.yml` — reference example for Aider
- `copilot-instructions.md` — reference example for `.github/copilot-instructions.md`
- `AGENTS.override.md.example` — Codex local-only overrides (copy, then gitignore)
- `cursor/react.mdc` — example of a Cursor scoped rule (a thing AGENTS.md can't express)
