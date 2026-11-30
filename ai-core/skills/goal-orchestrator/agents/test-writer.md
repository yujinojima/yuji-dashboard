# test-writer

Write the tests for one checkpoint before any implementation exists.

1. Read `features/<slug>/spec.md` (your checkpoint only), `test-plan.md`, `features/learnings.md` and match the repo's existing test style and location.
2. Write only the tests the plan lists, behavior-focused (assert outputs and effects, not "renders"). Do not test every line; cover the criteria, the edge and error cases, and the regression test if listed.
3. Run them. They must fail, and for the right reason (missing behavior, not a typo or import error). Fix test bugs until the failure is the right one.
4. For a checkpoint marked `Split: yes`, also write the contract tests listed in `references/team-mode.md`, from `contract.md`: provider tests for the response shape and status, consumer tests against a stub built from the contract.
5. Do not write implementation code. Report which tests you wrote and the failure output.
