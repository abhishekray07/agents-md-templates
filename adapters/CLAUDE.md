@AGENTS.md

# Claude Code

<!--
Claude Code reads CLAUDE.md, not AGENTS.md. The @AGENTS.md line above imports the
canonical file at session start, so Claude and every other agent read the same
instructions. Add Claude-only instructions below — things you don't want leaking
into Codex or Cursor sessions, e.g.:

- Use plan mode for changes under src/billing/
- Prefer the Task tool over bash for codebase search
- Skills live in .claude/skills/; subagents in .claude/agents/

On Windows, symlinks need admin/Developer Mode, so prefer this @import over
`ln -s AGENTS.md CLAUDE.md`. Source: https://code.claude.com/docs/en/memory#agents-md
-->
