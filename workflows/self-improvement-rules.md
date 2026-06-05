# Self-Improvement Rules

> Paste the sections that fit your workflow into your project `AGENTS.md` to make
> any coding agent more disciplined. You don't need all of them.
> Source: adapted from Boris Cherny's Claude Code team tips and community practice.

---

## Workflow Orchestration

### 1. Plan first
- Plan any non-trivial task (3+ steps or an architectural decision) before coding.
- If something goes sideways, STOP and re-plan immediately — don't keep pushing.
- Write a short, concrete spec upfront to reduce ambiguity.

### 2. Use subagents / parallel work
- Offload research, exploration, and parallel analysis so the main context stays clean.
- One task per subagent for focused execution (where your tool supports it).

### 3. Self-improvement loop
- After ANY correction from the user: update `AGENTS.md` with a specific rule to
  prevent the same mistake. Iterate until the mistake rate drops.

### 4. Verify before done
- Never mark a task complete without proving it works.
- Run tests, check logs, diff behavior against the base branch, show the evidence.
- Ask: "Would a staff engineer approve this?"

### 5. Demand elegance (balanced)
- For non-trivial changes, pause and ask "is there a simpler, more elegant way?"
- If a fix feels hacky, redo it cleanly now that you have full context.
- Skip this for simple, obvious fixes — don't over-engineer.

### 6. Autonomous bug fixing
- Given a bug report, just fix it. Point at the logs, errors, or failing tests and resolve them.

---

## Core Principles

- **Simplicity first.** Make every change as small as possible. Minimal blast radius.
- **No laziness.** Find root causes. No temporary patches. Senior-engineer standard.
- **Minimal impact.** Touch only what's necessary. Don't introduce incidental changes.

<!--
A note on where these live: in a single-tool setup, paste the relevant lines into
AGENTS.md. If a rule must run EVERY time with zero exceptions (format on save,
block writes to a protected path), it's not an instruction — it's a hook. Claude
Code has hooks in .claude/settings.json; most other agents have an equivalent.
Instructions are advisory; hooks are deterministic. See ../principles.md.
-->
