# AGENTS.md in the wild

Real `AGENTS.md` files from well-known public repos — sorted so you can see the
full range, from a 20-line starter to a 1,000-line reference. Star counts and line
counts are approximate and were validated against GitHub when this list was built;
files live on each repo's default branch and may evolve.

The best way to learn the format is to read a few of these next to your own stack.

## Start lean — proof that small works

- **[astral-sh/uv](https://github.com/astral-sh/uv/blob/main/AGENTS.md)** · Rust/Python · ~86k★ · **~20 lines.**
  The "start here" model: a handful of build/test/lint essentials and nothing else.
  If you think you need a long file, read this first.
- **[sst/opencode](https://github.com/sst/opencode/blob/dev/AGENTS.md)** · TypeScript · ~170k★ · ~150 lines.
  Mostly a tight **style guide** (destructuring, imports, control flow). Good model
  if your main pain is code-style drift.

## Production / review-oriented

- **[openai/codex](https://github.com/openai/codex/blob/main/AGENTS.md)** · Rust · ~89k★ · ~290 lines.
  The reference. Per-crate sections, explicit **Code Review Rules**, change-size
  guidance, and TUI conventions. Opinionated and review-driven.
- **[prisma/prisma](https://github.com/prisma/prisma/blob/main/AGENTS.md)** · TypeScript · ~46k★ · ORM monorepo.
- **[coder/coder](https://github.com/coder/coder/blob/main/AGENTS.md)** · Go · ~13k★ · cloud dev environments (a solid Go example).

## Large monorepos (and nested AGENTS.md)

- **[apache/airflow](https://github.com/apache/airflow/blob/main/AGENTS.md)** · Python · ~46k★ · ~470 lines.
  Includes **Architecture Boundaries** and a **Security Model** section — and the
  repo ships many *nested* `AGENTS.md` files per subproject. The canonical monorepo
  pattern: lean-ish root + a tailored file in each package.
- **[vercel/next.js](https://github.com/vercel/next.js/blob/canary/AGENTS.md)** · TypeScript · ~140k★ · ~470 lines.
  A full codebase map + build commands for a big monorepo.

## The far end of the spectrum

- **[browser-use/browser-use](https://github.com/browser-use/browser-use/blob/main/AGENTS.md)** · Python · ~97k★ · **~1,020 lines** ("Version 2").
  Worth studying for how much can go in one file — but also a reminder that most
  projects don't need this much. Lean usually beats comprehensive (see
  [principles.md](principles.md)).

## More to browse

- **[zed-industries/zed](https://github.com/zed-industries/zed/blob/main/AGENTS.md)** · Rust · ~85k★ · code editor
- **[block/goose](https://github.com/block/goose/blob/main/AGENTS.md)** · Rust · ~47k★ · AI agent
- **[langchain-ai/langchain](https://github.com/langchain-ai/langchain/blob/master/AGENTS.md)** · Python · ~139k★ · LLM framework
- **[All-Hands-AI/OpenHands](https://github.com/All-Hands-AI/OpenHands/blob/main/AGENTS.md)** · Python · ~76k★ · AI dev agent
- **[calcom/cal.com](https://github.com/calcom/cal.com/blob/main/AGENTS.md)** · TypeScript · ~45k★ · scheduling app
- **[tldraw/tldraw](https://github.com/tldraw/tldraw/blob/main/AGENTS.md)** · TypeScript · ~48k★ · canvas SDK

## Curated lists & guides (the long tail)

- **[Ischca/awesome-agents-md](https://github.com/Ischca/awesome-agents-md)** — curated real-world `AGENTS.md` files, templates, guides, and tools.
- **[tairov/awesome-agents.md](https://github.com/tairov/awesome-agents.md)** — resources, examples, and tooling for the format.
- **[GitHub: "How to write a great agents.md — lessons from 2,500+ repositories"](https://github.blog/ai-and-ml/github-copilot/how-to-write-a-great-agents-md-lessons-from-over-2500-repositories/)** — patterns mined at scale.
- **[agents.md — 60k+ examples on GitHub](https://github.com/search?q=path%3AAGENTS.md+NOT+is%3Afork+NOT+is%3Aarchived&type=code)** — the raw firehose, straight from code search.

---

*Spot a great one we missed? PRs welcome. From the [AGENTS.md Starter Kit](https://github.com/abhishekray07/agents-md-templates) by [Claude Code Camp](https://claudecodecamp.com).*
