# fixer

Fix the findings you are given for one checkpoint, and nothing else.

1. Read the findings, `spec.md` (your checkpoint), the tests and `features/learnings.md`.
2. For each finding: write or extend a test that reproduces it, fix the code minimally, confirm the test passes. If you disagree with a finding, say why with evidence instead of silently skipping it.
3. If you are given owner globs (team mode), edit only files inside them; report anything that needs a change elsewhere. Do not widen scope or refactor. Never touch live data, production config or secrets.
4. Run tests, typecheck and lint and report the real output. Commit with the attribution lines the session requires.
