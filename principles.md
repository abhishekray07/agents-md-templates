# AGENTS.md Principles

> Everything that makes an agent instruction file actually work — from the open
> `AGENTS.md` standard, Anthropic's and OpenAI's official guidance, HumanLayer's
> research, and hard-won community lore. Most of this is tool-agnostic; where a
> tool differs, it's called out.

---

## The Attention Budget

Frontier models reliably follow roughly **150–200 instructions** before adherence
starts to degrade. Your agent's system prompt already spends a chunk of that
(Claude Code's uses ~50). Your instruction file competes for what's left.

And the failure mode isn't graceful. When a file has too many instructions, the
model doesn't selectively drop the weak ones — **adherence drops across the board.**
A bloated file makes *every* rule less likely to be followed, including the good ones.

**The math is simple: every line you add makes every other line less likely to be
followed.** Treat the file as a budget, not a wiki.

Source: [HumanLayer — Writing a Good CLAUDE.md](https://www.humanlayer.dev/blog/writing-a-good-claude-md), [Anthropic — Best Practices](https://code.claude.com/docs/en/best-practices)

---

## Advisory, Not Enforced — Instructions vs Hooks

An `AGENTS.md`/`CLAUDE.md` is **context, not configuration.** The agent reads it and
tries to comply, but there's no guarantee — especially for vague or conflicting
rules. If something must happen *every time, with zero exceptions* (format on save,
block writes to a protected path, run a security scan), don't write it as an
instruction. Write it as a **hook**.

- **Instructions** (`AGENTS.md`, rules) — judgment and guidance. Advisory.
- **Hooks** (Claude Code `.claude/settings.json`; equivalents elsewhere) — shell
  commands fired at lifecycle events. Deterministic. Guaranteed.

If you find yourself writing "ALWAYS run X" and being disappointed it sometimes
doesn't, you wanted a hook.

Source: [Anthropic — Hooks Guide](https://code.claude.com/docs/en/hooks-guide)

---

## What to Include vs Exclude (Anthropic's table, universally true)

| Include | Exclude |
|---------|---------|
| Bash commands the agent can't guess | Anything it can figure out by reading code |
| Code style rules that differ from defaults | Standard language conventions it already knows |
| Testing instructions and preferred runners | Detailed API docs (link to them instead) |
| Repository etiquette (branch naming, PRs) | Information that changes frequently |
| Architectural decisions specific to the project | Long explanations or tutorials |
| Developer environment quirks | File-by-file descriptions of the codebase |
| Common gotchas / non-obvious behavior | Self-evident practices like "write clean code" |

**The test:** before adding a line, ask *"could the agent figure this out by reading
my code?"* If yes, don't add it.

Source: [Anthropic — Best Practices](https://code.claude.com/docs/en/best-practices)

---

## One Standard: AGENTS.md, and Why One File

Before the standard, every tool had its own file and you maintained the same rules
five times. `AGENTS.md` is the convergence point — an open format stewarded by the
Linux Foundation, read natively by Codex, Cursor, Windsurf, Zed, Amp, opencode,
Jules, Devin, and more, with one-line bridges for the rest.

The principle: **one source of truth, thin bridges, tool-specific files only for
what the standard can't express.**

```
AGENTS.md            ← you maintain this
CLAUDE.md            → @AGENTS.md            (bridge — references, never copies)
.gemini/settings.json→ context.fileName       (bridge)
.aider.conf.yml      → read: AGENTS.md        (bridge)
```

A copied rule is a rule that will drift. A *referenced* rule can't.

Source: [agents.md](https://agents.md/)

---

## Nearest Wins: Hierarchy and Nested Files

Every native-`AGENTS.md` tool uses the same resolution: walk the directory tree;
the file **closest to the edited file wins**; an explicit chat prompt overrides
everything. This is what makes monorepos tractable — a lean root file plus a small
`AGENTS.md` inside each package, each tailored to its subproject. (OpenAI's main
repo ships ~88 of them.)

Claude Code follows the same shape with `CLAUDE.md` (root + subdir files load on
demand) and `.claude/rules/`. Use nesting to keep the root file short: push
directory-specific conventions down into the directory that needs them.

Two nuances worth knowing. **Merge vs replace:** CLAUDE.md concatenates *every*
file in the tree (additive); Codex concatenates too but takes **one file per
directory** (`AGENTS.override.md` shadows `AGENTS.md` there). For plain `AGENTS.md`
files with no overrides the result is identical — root→file concatenates, nearest
wins. **The bridge doesn't nest:** Claude Code's directory walk keys off the
`CLAUDE.md` filename, not `AGENTS.md`. A root `@AGENTS.md` import (or symlink)
bridges only the root — a nested `services/api/AGENTS.md` won't auto-load in Claude
unless that directory also has a `CLAUDE.md`. In a monorepo, drop a one-line
`CLAUDE.md` containing `@AGENTS.md` in every package that ships its own `AGENTS.md`.
See [compatibility.md](compatibility.md) for the full per-tool comparison.

Source: [agents.md FAQ](https://agents.md/), [OpenAI Codex — AGENTS.md guide](https://developers.openai.com/codex/guides/agents-md), [Anthropic — Memory](https://code.claude.com/docs/en/memory)

---

## Local Overrides Belong in a Separate, Gitignored File

The committed file is for the team. Your machine-specific tweaks — a different
local port, an experiment flag, "explain before big refactors" — go in a local
override that you never commit:

- **Codex:** `AGENTS.override.md` — note it *replaces* the `AGENTS.md` in the same
  directory (Codex loads one file per dir), so it must hold the full guidance for
  that dir, not just a tweak
- **Claude Code:** `CLAUDE.local.md`
- **Aider:** a second `read:` target

Add it to `.gitignore` the day you create it. The moment an override file is
committed, it stops being an override and becomes another source of drift.

---

## Size Caps and the Silent-Truncation Trap

"Keep it lean" isn't only about the attention budget — several tools hard-cap the
file and **truncate the rest silently:**

| Tool | Cap |
|------|-----|
| General guidance | ~150 lines before adherence noticeably drops |
| Claude Code | target <200 lines/file (loaded in full every session) |
| Codex | `project_doc_max_bytes`, default 32 KiB **combined** — Codex stops adding files once the total is hit |
| Windsurf / Devin | 12,000 chars per workspace rule file; 6,000 char global rules file |

A 500-line file on Codex isn't "thorough" — half of it may never reach the model.
If instructions seem ignored, check the size cap before anything else.

Source: [agents.md](https://agents.md/), [Anthropic — Memory](https://code.claude.com/docs/en/memory), [Windsurf docs](https://docs.windsurf.com/)

---

## What Scoped Rules Cost (Claude Code specifics)

Splitting instructions into many scoped-rule files feels free. In Claude Code it
isn't. `.claude/rules/` files are **re-injected as `<system-reminder>` blocks on
tool-call results** throughout a session — which buys higher attention but
multiplies token cost.

Community instrumentation found 11 rule files (~6,200 tokens) re-injected across
~30 tool calls consumed **~93,000 tokens — nearly half a 200K context window.**

| Component | Tokens | % of 200K |
|-----------|-------:|----------:|
| Initial load (system prompt + CLAUDE.md + rules) | ~43K | 21% |
| Rule re-injections (~30 tool calls) | ~93K | 46% |
| Actual conversation | ~50K | 25% |

The takeaway: a 500-token rule file doesn't cost 500 tokens — it costs 500 ×
(number of tool calls). **Keep it to 3–5 rule files, each under ~30 lines, and
path-scope aggressively** so they only load when relevant. (Path-scoped rules
trigger on the *Read* tool, not Write/Edit, and once loaded they stay for the
session.)

Source: [GitHub issue #32057](https://github.com/anthropics/claude-code/issues/32057), [GitHub issue #23478](https://github.com/anthropics/claude-code/issues/23478)

---

## AGENTS.md vs Skills — The Live Debate

There's a real argument worth knowing. One camp (and at least one widely-shared
eval writeup, *"AGENTS.md outperforms skills in our agent evals,"* HN Jan 2026)
finds a single well-structured `AGENTS.md` beats a pile of on-demand skills for
many tasks. The other camp — Anthropic's own guidance — says push *sometimes*-
relevant, multi-step knowledge into **skills** so it loads only when needed,
keeping the always-on file lean.

Both are right about different things:

- **Always-on, broad facts** (commands, structure, conventions) → `AGENTS.md`.
- **Sometimes-relevant, multi-step procedures** (a release runbook, a tricky
  migration) → a skill (Claude Code) or a nested/linked doc the agent reads on demand.

The shared lesson from the debate, repeated on HN: *"a good AGENTS.md is a model
upgrade; a bad one is worse than no docs at all."* Which is why the next section
matters most.

Source: Hacker News discussions (2026): *AGENTS.md outperforms skills in our evals*; *A good AGENTS.md is a model upgrade*

---

## Be Specific Enough to Verify

The agent follows concrete instructions far better than aspirational ones. For each
line ask: *"could I tell from the output whether this was followed?"*

```markdown
# Bad — too vague to verify
- Write good error handling

# Good — specific and checkable
- Catch specific exceptions, not bare `Exception`. Log what was attempted, with
  what args, for which user. Return a user-facing message.
```

---

## The "Don't X, Do Y" Rule

Every prohibition needs its replacement. A bare "don't" leaves the agent guessing.

```markdown
# Bad
- Don't use `any` in TypeScript

# Good
- Don't use `any` — use `unknown` and narrow with a type guard
```

---

## Emphasis Keywords Work — Sparingly

`IMPORTANT:`, `YOU MUST`, and `NEVER` measurably improve adherence to the rules
that carry them. But the effect is relative: if every rule is IMPORTANT, none of
them are. Reserve emphasis for the 2–3 rules that genuinely matter.

Source: [Anthropic — Best Practices](https://code.claude.com/docs/en/best-practices)

---

## Never Send an LLM to Do a Linter's Job

These do **not** belong in an agent file:

- "Use 2-space indentation"
- "Always add trailing commas"
- "Sort imports alphabetically"
- "Use single quotes"

Linters and formatters are deterministic and free. An LLM is neither. Spend the
attention budget on judgment calls that need understanding context, and let
prettier/eslint/ruff/gofmt handle the mechanical rules — ideally enforced by a hook.

Source: [HumanLayer — Writing a Good CLAUDE.md](https://www.humanlayer.dev/blog/writing-a-good-claude-md)

---

## Progressive Disclosure

Don't stuff every doc into the file. Keep task-specific docs separate and tell the
agent *when* to read them:

```markdown
## References
- For auth flows or Stripe errors: see docs/stripe-guide.md
- For database migrations: see docs/migration-guide.md
```

This is dramatically cheaper than embedding the whole file. The mental model: the
agent file is the index; `docs/` is the library; the agent pulls a book when it
needs one.

Claude Code's `@path/to/file` import is the exception — use it for files the agent
needs *every* session (a README, the canonical `AGENTS.md`). Imports load in full
at launch, so they don't save context; they're for composition, not laziness.

Source: [HumanLayer](https://www.humanlayer.dev/blog/writing-a-good-claude-md), [Anthropic — Memory](https://code.claude.com/docs/en/memory)

---

## The Verification Loop

The single highest-leverage thing you can add. Give the agent a way to check its
own work — a test command, a build, a screenshot to diff — and it closes the loop
itself instead of handing you broken work to notice.

> "Give Claude a way to verify its work. If it has that feedback loop, it will
> 2-3x the quality of the final result." — Boris Cherny

Put the commands in the file so the agent runs them:

```markdown
## Verification
After every change, run in order and fix what fails:
1. `[typecheck]`  2. `[test]`  3. `[lint]`  4. `[build]`
```

Source: [Boris Cherny](https://x.com/bcherny/status/2007179832300581177), [Anthropic — Best Practices](https://code.claude.com/docs/en/best-practices)

---

## The Self-Improvement Loop

The highest-ROI habit: after every correction, tell the agent to write the rule
itself.

> After you correct it, end with: *"Update AGENTS.md so you don't make that mistake
> again."* The model is eerily good at writing rules for itself. Edit them down,
> and keep iterating until the mistake rate measurably drops.

Over weeks the file accumulates your team's institutional knowledge. (In Claude
Code, "remember this for next time" routes to *auto memory* — Claude's own
machine-local notes — while "update AGENTS.md/CLAUDE.md" writes the shared,
committed file. Pick the one whose audience you intend.)

Source: [Boris Cherny's team tips](https://x.com/bcherny/status/2017742741636321619)

---

## Anti-Patterns

| Anti-pattern | Why it fails | Do instead |
|---|---|---|
| Auto-generate and walk away | `/init`-style output is generic and bloated | Generate, then ruthlessly cut |
| Over ~150 lines | Adherence drops uniformly; some tools truncate | Lean root + nested files |
| Personality instructions | "Be a senior engineer" wastes budget | The agent already has strong system behavior |
| `@`-embedding long docs | Loads the whole file every session | Pitch *when* to read it |
| Pasted code snippets | Go stale fast | Use `file:line` references |
| Formatting rules | LLMs are nondeterministic; linters aren't | prettier/eslint/ruff + a hook |
| Negative-only rules | The agent doesn't know what to do | "Don't X — do Y instead" |
| Copying rules across tools | Five files that drift apart | One `AGENTS.md` + bridges |
| Treating it as documentation | It's an onboarding brief, not a wiki | Keep it lean, link to `docs/` |

---

## Troubleshooting: "The agent isn't following my file"

1. **It's too long / hit a cap.** Check size first (see caps above). Trim to the
   lines that prevent real mistakes.
2. **Rules conflict.** Two files (or two lines) giving different guidance → the
   agent picks one arbitrarily. Each rule should live in exactly one place.
3. **It's too vague.** "Handle errors properly" isn't followable. Rewrite as
   concrete, checkable statements.
4. **It's not loaded.** Confirm the file is where the tool looks (Claude `/memory`;
   Gemini `/memory show`; Codex reads root→cwd). A bridge in the wrong place loads nothing.
5. **You needed a hook.** Must-happen-every-time rules are deterministic concerns —
   move them to a hook.
6. **It conflicts with the system prompt.** Built-in tool/safety behavior wins,
   silently. Work with the grain instead of trying to override it.
7. **(Claude) too many scoped rules.** Re-injection is eating the context window —
   consolidate to 3–5, path-scope them, keep each short.

Source: [Anthropic — Memory](https://code.claude.com/docs/en/memory), [GitHub issue #32057](https://github.com/anthropics/claude-code/issues/32057)

---

## Further Reading

- [agents.md](https://agents.md/) — the standard, supported tools, FAQ
- [Anthropic — Claude Code Best Practices](https://code.claude.com/docs/en/best-practices)
- [Anthropic — How Claude remembers your project](https://code.claude.com/docs/en/memory) — CLAUDE.md, `.claude/rules/`, the AGENTS.md bridge, auto memory
- [OpenAI Codex docs](https://developers.openai.com/codex/) — AGENTS.md, override files, config discovery
- [Cursor Rules](https://docs.cursor.com/context/rules) · [Gemini CLI config](https://github.com/google-gemini/gemini-cli) · [Copilot custom instructions](https://docs.github.com/en/copilot/customizing-copilot) · [Windsurf rules](https://docs.windsurf.com/) · [Aider conventions](https://aider.chat/docs/usage/conventions.html)
- [HumanLayer — Writing a Good CLAUDE.md](https://www.humanlayer.dev/blog/writing-a-good-claude-md)
- [Boris Cherny — team tips](https://x.com/bcherny/status/2017742741636321619) · [personal setup](https://x.com/bcherny/status/2007179832300581177)
- [Matt Pocock — My AGENTS.md file](https://www.aihero.dev/my-agents-md-file-for-building-plans-you-actually-read)
- [GitHub issue #32057](https://github.com/anthropics/claude-code/issues/32057) — rule re-injection token cost
- Companion repo: [claude-md-templates](https://github.com/abhishekray07/claude-md-templates) — the Claude-Code-only deep layer (skills, subagents, hooks)

---

*From the AGENTS.md Starter Kit by [Claude Code Camp](https://claudecodecamp.com)*
