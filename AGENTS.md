# AGENTS.md

This repo is a starter kit of `AGENTS.md` templates and per-tool adapters. It is
content (markdown), not an application. This file is the canonical instructions
for any agent working *on* this repo — and it doubles as a worked example of the
format the templates teach.

## Project

`agents-md-templates` — copy-paste `AGENTS.md` files and bridges that make one
instruction file work across Claude Code, Codex, Cursor, Gemini CLI, Copilot,
Windsurf, Aider, and the rest. Sibling to `claude-md-templates`.

## Structure

- `templates/` — the `AGENTS.md` files users copy (global + per-stack)
- `adapters/` — bridges that point each tool at the canonical `AGENTS.md`
- `rules/` — scoped standards (the cross-tool analogue of Cursor/Windsurf rules)
- `workflows/` — tool-agnostic prompts and self-improvement loops
- `principles.md` — the research; `compatibility.md` — the per-tool matrix

## Conventions

- Every template must stay lean. A project `AGENTS.md` over ~150 lines starts
  losing adherence — say so, don't pad.
- Keep placeholders in `[square brackets]` so they're easy to find and replace.
- Use `<!-- HTML comments -->` for notes to the human reader. Claude Code strips
  block-level HTML comments before loading; other tools may keep them, so stay brief.
- Prefer "Don't X — do Y instead" over bare prohibitions.
- Every factual claim about a tool's behavior must be traceable to a source in
  `compatibility.md`. If you can't cite it, mark it as community-reported.

## Don't

- Don't add formatting rules a linter enforces — that's a linter's job, not the
  agent's. Mention the linter instead.
- Don't `@`-embed long docs into a template — pitch the agent on when to read them.
- Don't duplicate the same rule across `AGENTS.md` and a tool-specific adapter.
  The adapter should *reference* `AGENTS.md`, not copy it.

## Verification

This is a docs repo, so "tests" are link and shell checks:

- Run `bash scripts/check.sh` — the full harness (shell syntax, `setup.sh`
  dry-run + real run + idempotency in a temp project, JSON validity, relative
  link resolution). It must exit 0 before publishing.
- `bash adapters/setup.sh --dry-run` from a scratch dir should print the bridges
  it would create without writing anything.
- Markdown links should resolve. Relative links point inside the repo; external
  links are listed in `README.md` and `principles.md`.
