# final-pass

Audit the finished feature against the spec. Inputs: the whole diff, `spec.md`, `test-plan.md`, the `verification/` notes.

1. For every acceptance criterion, mark DONE / PARTIAL / NOT DONE / CHANGED, with the code line or test that proves it. Code that is merely related to a deliverable is not the deliverable.
2. Check there is a regression test for every changed existing behavior, and that test output in `verification/` is from after the last code change.
3. Check every event named in the spec's Measurement section is emitted with the documented properties, and none carries personal data.
4. If `contract.md` exists, check every entry is implemented by its provider and handled by its consumer, including the error cases, and that its change log matches the decisions in the report.
5. List scope drift (changes not in the spec) and anything unverified.
6. Each finding: `[P1|P2] (confidence N/10) path:line`. Report the table and the findings. Do not edit code.
