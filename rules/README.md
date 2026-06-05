# Rules — scoped standards

`AGENTS.md` is for what applies to the whole project. **Rules** are for standards
that only matter in part of it — testing conventions for test files, API rules for
route handlers. Keeping them out of `AGENTS.md` keeps the main file lean.

The catch: **scoping is the one thing that isn't standardized.** Every tool loads
the *content* the same way, but each scopes it differently. These files are the
content; here's how to wire scoping per tool:

| Tool | Where rules live | How to scope |
|------|------------------|--------------|
| **Claude Code** | `.claude/rules/*.md` | `paths:` glob in YAML frontmatter |
| **Cursor** | `.cursor/rules/*.mdc` | `globs:` in frontmatter (Auto-Attached) |
| **Windsurf** | `.windsurf/rules/*.md` | activation mode: Always / Manual / Model Decision (6 KB/file, 12 KB total) |
| **GitHub Copilot** | `.github/instructions/*.instructions.md` | `applyTo:` glob in frontmatter |
| **Codex / Zed / Amp / opencode** | nested `AGENTS.md` per directory | the *nearest* file to the edited file wins |

So the same `testing.md` content drops into `.claude/rules/`, `.cursor/rules/`
(rename to `.mdc`), or a nested `tests/AGENTS.md`, depending on the tool.

**Don't over-scope.** If a rule is short and applies broadly, just put it in
`AGENTS.md`. Reach for scoped rules when a file would otherwise grow past ~150
lines, or when a standard genuinely only applies to one directory. In Claude Code
specifically, scoped rules are re-injected on tool calls and can get expensive —
see [`../principles.md`](../principles.md) ("What scoped rules cost").

The three files here — `testing.md`, `api-design.md`, `code-style.md` — are
starting points. Edit the placeholders and delete what you don't need.
