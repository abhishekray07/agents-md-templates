# Personal agent preferences

Cross-tool preferences that apply to every project on your machine. Unlike a
project `AGENTS.md` (committed, shared with your team), this is *yours*. Each
tool reads its global file from a different place — see the install notes below.

## Preferences
- Ask before committing to git
- Prefer editing existing files over creating new ones
- Run tests after making changes
- Keep code simple — no over-engineering
- No unnecessary comments or docstrings

## Workflow
- When something goes sideways, stop and re-plan — don't keep pushing
- After finishing a task: run typecheck, tests, and lint before calling it done

## Style
- Prefer small, focused functions
- Use early returns over nested conditionals

<!--
WHERE THIS FILE GOES (global / user scope), per tool:

- Codex CLI    ->  ~/.codex/AGENTS.md
- Claude Code  ->  ~/.claude/CLAUDE.md   (or import this file from there)
- Gemini CLI   ->  ~/.gemini/GEMINI.md   (or set context.fileName=AGENTS.md)
- Cursor       ->  Settings > Rules > User Rules (paste the content)
- Aider        ->  ~/.aider.conf.yml  ->  read: ~/.config/aider/AGENTS.md

Keep this under ~15 lines of actual rules. It loads on every project, in every
session — every line competes for attention with the project file. See
../principles.md ("The attention budget").
-->
