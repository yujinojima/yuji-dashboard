---
pattern: modal-contract
agent: frontend-builder
project: allok8r
activates_when:
  paths:
    - "allok8r/src/lib/hooks/use-modal.ts"
    - "allok8r/src/components/modals/**"
    - "allok8r/src/components/modal-manager.tsx"
  symbols: ["openModal", "useModal", "ModalName", "ModalContent"]
  keywords: ["modal", "openModal", "closeModal"]
severity: critical
source: progress.txt (ALLOK8R Codebase Patterns)
---

## Context
ALLOK8R has a global modal system. Any component can call `openModal(name, data)` to dispatch a modal by name. The modal receives `data` and renders in a fixed portal. This p-prim applies any time a frontend-builder adds, wires, or debugs a modal.

## Naive resource (what fails)
The modal system looks typed because modals are React components. Defaulting to "TypeScript will catch a mismatch" is the naive resource. Two failure modes recur:

1. **Key mismatch.** Caller passes `{ payId: 123 }` but the modal reads `data.paymentId`. `openModal` signature is `(name: ModalName, data: Record<string, unknown>)` — there is no typed contract. The action button silently POSTs to `/api/.../undefined`.
2. **Half-wired modal.** Developer adds `'new-modal-name'` to the `ModalName` union in `use-modal.ts` but forgets the case in `modal-manager.tsx`'s `ModalContent` switch. Result: opening the modal renders the "Modal not yet implemented" fallback shell, and the bug looks like a caller problem.

## Sophisticated resource (what works)
Treat the modal system as **contractually untyped**. Every modal touch requires verification of BOTH sides:

1. **Key match check.** Grep the modal component for every `data.xxx` access and confirm the caller passes exactly those keys. No partial matches, no reshaping.
2. **Registration check.** When adding or renaming a modal:
   - `allok8r/src/lib/hooks/use-modal.ts` — add the name to `ModalName`.
   - `allok8r/src/components/modal-manager.tsx` — add a case in the `ModalContent` switch rendering the component.
   - **Both files in the same commit.** Either one alone ships a broken modal.

Canonical pair to grep when debugging a broken modal:
```bash
rg "ModalName\s*=" allok8r/src/lib/hooks/use-modal.ts
rg "case '" allok8r/src/components/modal-manager.tsx
```

## Plausibility check
Before writing modal code, answer:
1. Have I grepped the modal component for every `data.xxx` access, and do my caller keys match exactly (not approximately)?
2. Did I update BOTH `use-modal.ts` (ModalName union) AND `modal-manager.tsx` (ModalContent switch) in this change?

## Defusion trigger
If any of these symptoms appear in `commits.jsonl` against this project in a rolling 7-day window, surface this p-prim:
- API call to path ending `/undefined` in logs or screenshots.
- Modal renders "Modal not yet implemented" fallback.
- Fix commit touches only caller OR only receiver for a modal data shape.
