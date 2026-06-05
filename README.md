# The AGENTS.md Starter Kit

> One instruction file that works across the major coding agents — Claude Code,
> Codex, Cursor, Gemini CLI, Copilot, Windsurf, Aider, Zed, and 20+ more. Set it up
> in 5 minutes. No lock-in, just markdown in the right places.

`AGENTS.md` is an open standard (stewarded by the Linux Foundation, used in
[60,000+ repos](https://github.com/search?q=path%3AAGENTS.md&type=code)). This kit
gives you the templates, the per-tool bridges, and the research behind both.

> The companion repo, **[claude-md-templates](https://github.com/abhishekray07/claude-md-templates)**,
> goes deep on the Claude-Code-only layer (skills, subagents, hooks, `.claude/rules/`).
> Use this repo for the universal file; use that one to go deeper on Claude Code.

---

## Build it in one line

Paste this to your coding agent (Claude Code, Codex, Cursor, Gemini CLI…) **from inside your project**:

```
Read https://raw.githubusercontent.com/abhishekray07/agents-md-templates/main/templates/generic.md and https://raw.githubusercontent.com/abhishekray07/agents-md-templates/main/principles.md. Then write an AGENTS.md for THIS project: detect the stack, fill in the real build/test/lint commands, the directory structure, and 3-5 conventions you infer from the code. Keep it under 150 lines and skip anything a linter already enforces. If an AGENTS.md already exists, update it in place and show me the diff — do not overwrite it. Then download https://raw.githubusercontent.com/abhishekray07/agents-md-templates/main/adapters/setup.sh, show it to me, and run it with --dry-run first so I can confirm the bridges before anything is written.
```

It reads the standard, writes an `AGENTS.md` tuned to your codebase, and runs the
bridge script so the same file works in every tool. Review what it generates —
the best `AGENTS.md` files are hand-tuned, not auto-dumped.

**Prefer the shell?**

```bash
git clone https://github.com/abhishekray07/agents-md-templates
cp agents-md-templates/templates/generic.md ./AGENTS.md   # then edit it
bash agents-md-templates/adapters/setup.sh                # wire up every tool
```

---

## Why one file

Every AI coding tool reads a config file. Left alone, you end up maintaining
`CLAUDE.md`, `.cursorrules`, `GEMINI.md`, `copilot-instructions.md`, and
`.windsurfrules` — the same rules, copied five times, drifting apart.

`AGENTS.md` is the convergence point. Most tools read it natively; the few that
don't can be pointed at it with a one-line bridge. **Write once, every agent reads
the same thing.**

```
your-project/
├── AGENTS.md              ← the single source of truth (committed)
├── CLAUDE.md             → "@AGENTS.md"   (bridge, created by setup.sh)
├── .gemini/settings.json → context.fileName: AGENTS.md   (bridge)
├── .aider.conf.yml       → read: AGENTS.md   (bridge)
└── .github/copilot-instructions.md → "follow AGENTS.md"   (bridge)
```

## Who reads what

| Tool | Reads `AGENTS.md`? | What you do |
|------|:---:|---|
| Codex, Cursor, Windsurf, Zed, Amp, opencode, Jules, Devin, goose, Warp, RooCode | ✅ native | nothing |
| **Claude Code** | ❌ reads `CLAUDE.md` | `@AGENTS.md` import or symlink |
| **Gemini CLI** | ❌ reads `GEMINI.md` | set `context.fileName` to `AGENTS.md` |
| **Aider** | ⚙️ configurable | `.aider.conf.yml` → `read: AGENTS.md` |
| **GitHub Copilot** | ⚙️ partial | `.github/copilot-instructions.md` stub |

`setup.sh` creates every bridge in that right column for you. Full matrix, size
caps, and sources: **[compatibility.md](compatibility.md)**.

## What goes in AGENTS.md

Keep it lean — a project file over ~150 lines starts losing adherence. Include
what an agent can't guess; leave out what it can.

| ✅ Include | ❌ Leave out |
|-----------|-------------|
| Build / test / lint commands | Anything inferable from the code |
| Stack + versions | Standard language conventions |
| Project structure (key dirs) | File-by-file descriptions |
| Conventions that differ from defaults | Formatting a linter enforces |
| Verification steps (run before done) | Long tutorials / API dumps (link instead) |
| Gotchas and non-obvious behavior | "Write clean code" filler |

The decision rule: *would removing this line cause the agent to make a mistake?*
If not, cut it. See **[principles.md](principles.md)** for the full reasoning.

## Examples in the wild

The format clicks fastest when you read real files next to your own stack. A few:

- **[astral-sh/uv](https://github.com/astral-sh/uv/blob/main/AGENTS.md)** — ~20 lines. Proof that lean works.
- **[openai/codex](https://github.com/openai/codex/blob/main/AGENTS.md)** — ~290 lines with explicit code-review rules. The reference.
- **[apache/airflow](https://github.com/apache/airflow/blob/main/AGENTS.md)** — a monorepo with many *nested* `AGENTS.md` files (the pattern for large repos).

See **[EXAMPLES.md](EXAMPLES.md)** for a dozen more — Next.js, Zed, LangChain, Prisma, cal.com, browser-use, OpenHands — plus curated awesome-lists.

## What's in this kit

| Path | What it is |
|------|-----------|
| `templates/generic.md` | Fill-in-the-blank `AGENTS.md` for any stack |
| `templates/nextjs-typescript.md` | Next.js / React / TypeScript |
| `templates/python-fastapi.md` | Python / FastAPI |
| `templates/minimal.md` | The smallest useful starting point |
| `templates/global.md` | Personal cross-tool preferences (user scope) |
| `adapters/setup.sh` | Bridge generator — wires `AGENTS.md` into every tool |
| `adapters/*` | Reference examples of each bridge |
| `adapters/cursor/react.mdc` | Example of a tool-specific scoped rule |
| `rules/` | Scoped standards (testing, api-design, code-style) + per-tool scoping guide |
| `workflows/` | Tool-agnostic prompts + self-improvement loop |
| `scripts/check.sh` | Verification harness — syntax, `setup.sh` dry-run, JSON, links |
| `compatibility.md` | The full per-tool matrix: locations, formats, caps, sources |
| `EXAMPLES.md` | Real `AGENTS.md` files from well-known repos, annotated |
| `principles.md` | The research — why these patterns work |
| `cheatsheet.md` | One-page reference |

## Common mistakes

- **Writing a novel.** Over ~150 lines and most of it gets ignored. Codex even
  silently truncates past its size cap. A focused 50-line file beats a 500-line one.
- **Duplicating across tools.** Maintain `AGENTS.md`; let the others *reference* it.
  Don't copy the same rules into five files.
- **Auto-generating and walking away.** `/init`-style generators produce generic,
  bloated files. Generate, then ruthlessly cut.
- **Linter rules in the file.** "2-space indent," "trailing commas" — that's the
  linter's job. Don't spend the attention budget on it.
- **Over-scoping.** A short rule that applies broadly belongs in `AGENTS.md`, not in
  five per-tool scoped-rule files.

## Sources

Built on the people and docs that defined this space:

- [agents.md](https://agents.md/) — the open standard (Linux Foundation / Agentic AI Foundation)
- [Anthropic — Claude Code Best Practices](https://code.claude.com/docs/en/best-practices) — include/exclude table, verification loop
- [Anthropic — How Claude remembers your project](https://code.claude.com/docs/en/memory) — `CLAUDE.md`, `.claude/rules/`, the official `AGENTS.md` bridge
- [OpenAI Codex docs](https://developers.openai.com/codex/) — `AGENTS.md`, `AGENTS.override.md`, `config.toml` discovery
- [Cursor — Rules](https://docs.cursor.com/context/rules) — `.cursor/rules/*.mdc`, activation modes
- [Gemini CLI — configuration](https://github.com/google-gemini/gemini-cli/blob/main/docs/get-started/configuration.md) — `contextFileName`, `/memory`
- [GitHub Copilot — custom instructions](https://docs.github.com/en/copilot/customizing-copilot) — `copilot-instructions.md`, `applyTo` scoping
- [Windsurf — rules](https://docs.windsurf.com/windsurf/cascade/memories#rules) — `.windsurf/rules/`, size caps
- [Aider — conventions](https://aider.chat/docs/usage/conventions.html) — `read:` config
- [Boris Cherny's Claude Code team tips](https://x.com/bcherny/status/2017742741636321619) · [Matt Pocock — My AGENTS.md](https://www.aihero.dev/my-agents-md-file-for-building-plans-you-actually-read) · [HumanLayer — Writing a Good CLAUDE.md](https://www.humanlayer.dev/blog/writing-a-good-claude-md)
- Community lore on the debate: *"AGENTS.md outperforms skills in our evals"* and *"a good AGENTS.md is a model upgrade; a bad one is worse than no docs"* (Hacker News, 2026)

Full per-claim sourcing lives in [compatibility.md](compatibility.md) and [principles.md](principles.md).

## Future work

- [ ] More stack templates (Go, Rust, Rails, Django, Expo)
- [ ] A "split a 300-line file into AGENTS.md + scoped rules" migration guide
- [ ] An eval harness: prove your `AGENTS.md` actually changes agent behavior
- [ ] `setup.sh` flags for Windsurf/Devin `.devin/rules/` and Copilot `applyTo` scaffolding

---

*Built by [Claude Code Camp](https://claudecodecamp.com) — a weekly newsletter teaching developers how to get 10x more from their coding agents. Sibling to [claude-md-templates](https://github.com/abhishekray07/claude-md-templates).*
