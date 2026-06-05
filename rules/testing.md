---
description: Testing standards for test files
# Scope this per tool — see ./README.md:
#   Claude Code:  paths: ["tests/**", "**/*.test.*", "**/*.spec.*"]
#   Cursor:       globs: tests/**,**/*.test.*,**/*.spec.*
#   Copilot:      applyTo: "**/*.{test,spec}.*"
---

# Testing

- Write tests that verify behavior, not implementation details.
- Each test should have one clear assertion. Name it after what it proves.
- Use `describe` blocks to group related tests. Use `it` or `test` for individual cases.
- Test the public API of modules, not internal functions.
- Prefer real dependencies over mocks. Only mock external services (APIs, databases).
- Every bug fix must include a regression test that fails without the fix.
- Run the full test suite before marking any task complete: `[your test command]`

<!--
CUSTOMIZATION NOTES (Claude Code strips these before loading; other tools may not):

Replace [your test command] with your actual command (e.g., pytest, npm test,
go test ./...).

Adjust scope globs per tool (see ./README.md). Common patterns:
- Python: tests/**, **/*_test.py
- Go: **/*_test.go
- JavaScript/TypeScript: **/*.test.ts, **/*.spec.tsx
-->
