# AGENTS.md Cheatsheet

## The one-liner (paste to your agent, from your project)

```
Read the AGENTS.md standard + principles from github.com/abhishekray07/agents-md-templates,
write an AGENTS.md for THIS project (real build/test/lint commands, structure, 3-5
conventions, under 150 lines), then run adapters/setup.sh to wire it into every tool.
```

## The bridge map

```
AGENTS.md                          ← write here. one source of truth.
├─ Codex/Cursor/Windsurf/Zed/Amp   read it natively         (do nothing)
├─ Claude Code   → CLAUDE.md       "@AGENTS.md"             (import or symlink)
├─ Gemini CLI    → .gemini/settings.json  context.fileName  = AGENTS.md
├─ Aider         → .aider.conf.yml         read:            AGENTS.md
└─ Copilot       → .github/copilot-instructions.md          "follow AGENTS.md"
```
`bash adapters/setup.sh` creates all of these.

## AGENTS.md sections (in order)

```markdown
# AGENTS.md
[Project]      <- name + one sentence
## Stack       <- language, framework, DB, deploy target
## Structure   <- key directories only (5-7 lines)
## Commands    <- dev, build, test, test-one-file, lint
## Verification<- run in order before done
## Conventions <- 3-5 rules that differ from defaults
## Don't       <- anti-patterns + what to do instead
```

## Global (user-scope) file, per tool

```
Codex        ~/.codex/AGENTS.md
Claude Code  ~/.claude/CLAUDE.md
Gemini CLI   ~/.gemini/GEMINI.md
Cursor       Settings > Rules > User Rules
Aider        ~/.aider.conf.yml  ->  read: ~/.config/aider/AGENTS.md
```

## Size caps (know before you write)

```
AGENTS.md general   ~150 lines before adherence drops
Codex               32 KiB combined (project_doc_max_bytes) — stops adding past it
Windsurf/Devin      12,000 chars per workspace rule file; 6,000 char global
Claude Code         target <200 lines/file; scoped rules re-inject per tool call
```

## Do vs Don't

| Do | Don't |
|----|-------|
| Keep it lean (50-150 lines) | Write a 500-line manual |
| Copy-paste exact commands | "run the tests" (which command?) |
| One source of truth + bridges | Copy rules into 5 tool files |
| "Don't X — do Y instead" | Bare prohibitions |
| Linter for formatting | Formatting rules in the file |
| Nested AGENTS.md for subprojects | One giant root file in a monorepo |
| Update after every mistake | Generate once and forget |

## Local overrides (gitignored)

```
Codex        AGENTS.override.md          (loaded next to AGENTS.md)
Claude Code  CLAUDE.local.md
Aider        a second read: target
```

## Conflict resolution (all native-AGENTS.md tools)

```
nearest AGENTS.md to the edited file wins
explicit chat prompt overrides everything
```

---

*From the AGENTS.md Starter Kit by [Claude Code Camp](https://claudecodecamp.com)*
