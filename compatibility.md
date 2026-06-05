# Compatibility Matrix

Every AI coding tool reads an instruction file. They've converged on the same
idea — a markdown file in your repo the agent reads before doing anything — but
diverged on naming, location, hierarchy, and size limits. This is the reference
for all of them.

> **Accuracy note:** behaviors change between releases. Each row links its source.
> When this file disagrees with a tool's official docs, trust the official docs —
> and please open a PR.

---

## The landscape

| File | Tool(s) | Location | Format |
|------|---------|----------|--------|
| `AGENTS.md` | Codex, Cursor, Windsurf, Zed, Amp, opencode, Jules, Devin, goose, Warp, RooCode, Kilo Code, Factory, Junie… | Project root + nested per-dir | Markdown |
| `AGENTS.override.md` | Codex (override — *replaces* the dir's `AGENTS.md`) | Same dir as `AGENTS.md` | Markdown |
| `CLAUDE.md` | Claude Code | Root, `~/.claude/`, subdirs, `.claude/CLAUDE.md` | Markdown |
| `CLAUDE.local.md` | Claude Code (local) | Project root (gitignored) | Markdown |
| `GEMINI.md` | Gemini CLI | Root, `~/.gemini/`, subdirs | Markdown |
| `.cursor/rules/*.mdc` | Cursor (current) | `.cursor/rules/` | MDC (Markdown + frontmatter) |
| `.cursorrules` | Cursor (legacy) | Project root | Plain text |
| `.github/copilot-instructions.md` | GitHub Copilot | `.github/` | Markdown |
| `.github/instructions/*.instructions.md` | Copilot (scoped) | `.github/instructions/` | Markdown + `applyTo` frontmatter |
| `.devin/rules/*.md` | Windsurf / Devin Desktop (current) | `.devin/rules/` (preferred) or `.windsurf/rules/` | Markdown + `trigger` frontmatter |
| `.windsurfrules` | Windsurf (legacy single file) | Project root | Plain text |
| `CONVENTIONS.md` / configurable | Aider | anywhere, via config | Markdown |

---

## AGENTS.md — the cross-tool standard

The closest thing to universal. Open format, **stewarded by the Agentic AI
Foundation under the Linux Foundation**, used in 60,000+ open-source repos. It
emerged from OpenAI Codex, Amp, Jules, Cursor, and Factory.

- **It's just markdown.** No required fields. Use whatever headings help an agent.
- **Hierarchy:** root file plus nested `AGENTS.md` in subprojects. The **nearest
  file to the edited file wins**; an explicit chat prompt overrides everything.
  (OpenAI's main repo ships ~88 of them.)
- **Agents can use the commands you list** for verification — many will run your
  test command and fix failures before finishing, though exact behavior depends on
  each tool's permission model (some run automatically, some ask first).
- **Migrate** an existing file: `mv AGENT.md AGENTS.md && ln -s AGENTS.md AGENT.md`.

Native consumers (no bridge needed): **Codex, Cursor, Windsurf, Zed, Amp,
opencode, Jules, Devin, goose, Warp, RooCode, Kilo Code, Factory, Junie**, and a
growing list at [agents.md](https://agents.md/).

Source: [agents.md](https://agents.md/), [Agentic AI Foundation](https://aaif.io/)

---

## Hierarchy & nested files

Every native-`AGENTS.md` tool supports **nested files** — a root `AGENTS.md` plus
one inside each package — and resolves conflicts by **nearest-file-wins**. That
much matches `CLAUDE.md`. The merge mechanics differ in the details:

| | CLAUDE.md (Claude Code) | AGENTS.md (standard + Codex) |
|---|---|---|
| Nested files | root + parent dirs + subdirs | root + nested per package |
| Merge | concatenates **all** discovered files (additive), root→cwd | concatenates root→cwd; **one file per directory** |
| Per directory | loads `CLAUDE.md` *and* `CLAUDE.local.md` | picks one: `AGENTS.override.md` > `AGENTS.md` > fallback |
| Load timing | ancestors at launch; subdir files load **on demand** | whole chain at startup (Codex) |
| Conflict | nearest read last wins | nearest wins; chat prompt overrides all |
| Combined cap | none (per-file <200 lines advised) | 32 KiB combined (Codex) |

For the common case — plain `AGENTS.md` files, no overrides — the net result is the
same as CLAUDE.md: everything from root down to your file concatenates and the
closest wins. The divergence is the override/replace mechanism and the size cap.

**It's tool-dependent.** "AGENTS.md hierarchy" isn't one behavior:

- **Codex:** root→cwd concatenation, one file per directory, 32 KiB combined budget.
- **Windsurf / Devin:** `AGENTS.md` is processed by the Rules engine — root-level =
  always-on, subdirectory = auto-glob for that directory.
- **Claude Code:** ⚠️ Claude's nesting keys off the **`CLAUDE.md` filename, not
  `AGENTS.md`.** A root `@AGENTS.md` import (or `ln -s AGENTS.md CLAUDE.md`) bridges
  only the **root**. A nested `services/api/AGENTS.md` will **not** auto-load in
  Claude unless that directory also has a `CLAUDE.md`. In a monorepo, bridge each
  subproject — drop a one-line `CLAUDE.md` containing `@AGENTS.md` in every package
  that ships its own `AGENTS.md`.

Source: [agents.md FAQ](https://agents.md/), [OpenAI Codex — AGENTS.md guide](https://developers.openai.com/codex/guides/agents-md), [Devin — Cascade rules](https://docs.devin.ai/desktop/cascade/memories), [Anthropic — Memory](https://code.claude.com/docs/en/memory)

---

## Claude Code — `CLAUDE.md` (does NOT read AGENTS.md)

This is the single most common misconception. **Claude Code reads `CLAUDE.md`,
not `AGENTS.md`.** Bridge them:

```markdown
@AGENTS.md

## Claude Code
Use plan mode for changes under src/billing/
```

or symlink (Unix; on Windows use the `@import` — symlinks need admin):

```bash
ln -s AGENTS.md CLAUDE.md
```

`/init` in a repo that already has `AGENTS.md` reads it and folds it into the
generated `CLAUDE.md` (it also reads `.cursorrules` and `.windsurfrules`).

- **Locations** (load order, broad → specific): managed policy → `~/.claude/CLAUDE.md`
  → `./CLAUDE.md` or `./.claude/CLAUDE.md` → `./CLAUDE.local.md` → subdir files (on demand).
- **Size:** target **under 200 lines**; loaded in full every session.
- **Beyond CLAUDE.md:** `.claude/rules/` (path-scoped via `paths:` frontmatter),
  skills (`.claude/skills/`, on-demand), subagents (`.claude/agents/`), hooks
  (`.claude/settings.json`, deterministic), auto memory (Claude writes its own notes).
  The companion repo [claude-md-templates](https://github.com/abhishekray07/claude-md-templates)
  covers this layer in depth.

Source: [Anthropic — How Claude remembers your project](https://code.claude.com/docs/en/memory)

---

## Codex CLI — `AGENTS.md` + `AGENTS.override.md`

The most sophisticated discovery of any agent. Codex walks from project root down
to your working directory and, **in each directory, includes at most one
instructions file**: it checks `AGENTS.override.md` first, then `AGENTS.md`, then
any `project_doc_fallback_filenames`. So an `AGENTS.override.md` does **not** layer
on top of the `AGENTS.md` beside it — it **replaces** it for that directory. Files
from *different* directories still merge (root → cwd, nearest wins).

This makes `AGENTS.override.md` a *shadow*, not an *append*. Use it for:
- a temporary global override at `~/.codex/AGENTS.override.md` (replaces your global `AGENTS.md`), or
- a nested-directory override (e.g. `services/payments/AGENTS.override.md`) that supersedes broader rules for that subtree.
If you put one next to a committed root `AGENTS.md`, the committed file is **ignored**
in that directory — so the override must contain the full guidance you want, not just a tweak.

Configure in `~/.codex/config.toml`:

```toml
# alternative filenames Codex treats as instructions if AGENTS.md is missing
project_doc_fallback_filenames = ["TEAM_GUIDE.md", ".agents.md"]
# combined size budget across all loaded instruction files (default 32 KiB)
project_doc_max_bytes = 32768
```

- **Global:** `~/.codex/AGENTS.md` (or `~/.codex/AGENTS.override.md`).
- **The trap:** Codex concatenates files root→cwd and **stops adding files once the
  combined size hits `project_doc_max_bytes` (32 KiB by default)** — later/deeper
  guidance can be dropped. Raise the limit or split across nested directories.

Source: [OpenAI Codex — AGENTS.md guide](https://developers.openai.com/codex/guides/agents-md), [agents.md](https://agents.md/)

---

## Cursor — `.cursor/rules/*.mdc` (and reads `AGENTS.md`)

Cursor reads `AGENTS.md` natively, and adds its own scoped-rules system.

- **Current:** `.cursor/rules/*.mdc` — MDC files, each with an activation mode:
  - **Always On** — `alwaysApply: true`
  - **Auto Attached** — `globs: <pattern>`, loads when matching files are open
  - **Agent Requested** — `description:` only, the model decides
  - **Manual** — none of the above; apply via `@`-mention
- **Legacy:** `.cursorrules` (single file, deprecated but still read).
- Scaffold rules with the `/rules` command.

Use `AGENTS.md` for everything universal; use `.mdc` only for Cursor-specific
scoped activation. Example: [`adapters/cursor/react.mdc`](adapters/cursor/react.mdc).

Source: [Cursor — Rules](https://docs.cursor.com/context/rules), [agents.md](https://agents.md/)

---

## Gemini CLI — `GEMINI.md` (point it at AGENTS.md)

Hierarchical like Codex: `~/.gemini/GEMINI.md` → workspace root → subdirectories
(discovered as tools touch files). The filename is configurable — point it at the
standard:

```json
// .gemini/settings.json
{ "context": { "fileName": "AGENTS.md" } }
```

Inspect loaded context with `/memory show`; reload with `/memory refresh`.

Source: [Gemini CLI configuration](https://github.com/google-gemini/gemini-cli/blob/main/docs/get-started/configuration.md)

---

## GitHub Copilot — `.github/copilot-instructions.md`

- **Project-wide:** `.github/copilot-instructions.md`.
- **Scoped (since 2025):** `.github/instructions/*.instructions.md` with glob
  frontmatter:

  ```markdown
  ---
  applyTo: "**/*.tsx"
  ---
  Use functional components with TypeScript interfaces.
  ```

- Copilot doesn't `@import`, so bridge with a stub that says "follow `AGENTS.md`."
  Copilot's autonomous **coding agent** does read `AGENTS.md` natively; the stub is
  mainly for Chat / inline completions.

Source: [GitHub Copilot — custom instructions](https://docs.github.com/en/copilot/customizing-copilot)

---

## Windsurf / Devin Desktop — `.devin/rules/*.md`

Windsurf (Cognition) is now **Devin Desktop**; its docs live under `docs.devin.ai`.
The Cascade rules system:

- **Current:** `.devin/rules/*.md` (preferred), `.windsurf/rules/*.md` (legacy
  fallback), one file per rule. Each declares a `trigger:` in frontmatter:
  `always_on`, `glob` (with `globs:`), `model_decision`, or `manual` (`@`-mention).
- **Legacy:** the single-file `.windsurfrules` at the workspace root is still read.
- **Global:** `~/.codeium/windsurf/memories/global_rules.md` (always on).
- **Caps:** **12,000 characters per workspace rule file; 6,000 characters for the
  global rules file.** Also reads `AGENTS.md` natively (root = always-on,
  subdirectory = auto-glob).

Source: [Devin Desktop — Cascade Memories & Rules](https://docs.devin.ai/desktop/cascade/memories), [agents.md](https://agents.md/)

---

## Aider — configurable (`read: AGENTS.md`)

```yaml
# .aider.conf.yml
read: AGENTS.md
```

Aider's convention is `CONVENTIONS.md`, but `read:` accepts any file — so point it
straight at the standard.

Source: [Aider — conventions](https://aider.chat/docs/usage/conventions.html)

---

## Quick decision: CLAUDE.md vs AGENTS.md vs copilot-instructions.md

- **Use one tool?** Use that tool's native file.
- **Use Claude Code + anything else?** Make `AGENTS.md` the source of truth and
  bridge Claude with `@AGENTS.md`. Add a `CLAUDE.md` section only for Claude-only
  instructions you don't want leaking into Codex/Cursor.
- **Use Copilot too?** Add the `.github/copilot-instructions.md` stub. Keep its
  glob-scoped `.github/instructions/*` for genuinely Copilot-specific splits.

The pattern that scales: **one `AGENTS.md`, thin bridges, tool-specific files only
for features the standard can't express.**
