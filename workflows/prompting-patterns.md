# Prompting Patterns That Work

> 11 copy-paste prompts that work in any coding agent — Claude Code, Codex,
> Cursor, Gemini CLI, and the rest. Use them directly in your sessions.
> Sources: Boris Cherny's Claude Code team tips (Jan 31, 2026), Matt Pocock,
> community best practices.

---

## Planning

### 1. Start with a plan
```
I want to [your task]. Research the codebase and create a plan. Do NOT write any code yet.
```

### 2. Get a second opinion on the plan
```
Review this plan as a skeptical staff engineer. What's missing? What could go wrong? What would you push back on?
```

### 3. Surface unknowns before proceeding (Matt Pocock)
```
Make the plan extremely concise. At the end, give me a list of unresolved questions to answer before we start.
```
Forces the agent to tell you what it doesn't know. Two lines that prevent entire wrong directions.

### 4. Re-plan when stuck
```
This approach isn't working. Stop. Let's go back to the plan. What went wrong and what's a better approach?
```

---

## Quality

### 5. Demand elegance
```
Knowing everything you know now, scrap this and implement the elegant solution.
```
Use after a mediocre first attempt. The agent has full context by then — the second try is usually much better.

### 6. Make the agent your reviewer
```
Grill me on these changes and don't open a PR until I pass your test.
```
Flips the dynamic — the agent reviews your decisions instead of you reviewing its code.

### 7. Prove it works
```
Prove to me this works. Diff the behavior between main and this branch.
```

---

## Verification

### 8. Verify before you ship
```
Now verify your changes work. Run the full test suite, check for type errors, and fix anything that fails.
```

### 9. Self-improvement after mistakes
```
Update AGENTS.md so you don't make that mistake again.
```
Use this every time you correct the agent. Over time, AGENTS.md becomes a living document that prevents repeat mistakes. (In Claude Code, "remember this for next time" instead writes to auto memory — pick the one whose audience you want.)

---

## Bug Fixing

### 10. Autonomous fix
```
Go fix the failing CI tests.
```
Don't micromanage how. The agent will read the logs, identify the issue, and fix it.

### 11. Context dump fix
```
Here's the bug report from [Slack/Jira/user]: [paste it]. Fix it.
```
Zero context switching. Paste the thread and let the agent figure it out.

---

## Tips

- **Plan mode exists in most agents.** Claude Code (Shift+Tab twice), Cursor, and
  others let the agent draft a plan before acting. Use it for anything beyond a one-liner.
- **Give it a way to verify.** A test command, a build, a screenshot to compare —
  the single highest-leverage thing you can provide. It 2-3x's output quality.
- **Subagents / parallel sessions** let you throw more compute at a problem and keep
  the main context clean. Append "use subagents to investigate X" where supported.
