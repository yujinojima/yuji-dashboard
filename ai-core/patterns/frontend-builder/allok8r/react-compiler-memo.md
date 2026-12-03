---
pattern: react-compiler-memo
agent: frontend-builder
project: allok8r
activates_when:
  paths:
    - "allok8r/src/**/*.tsx"
    - "allok8r/src/**/*.ts"
  symbols: ["useCallback", "useMemo", "useMutation"]
  keywords: ["react compiler", "memoization", "memoize"]
severity: medium
source: progress.txt; React 19 Compiler lint failures on manual memo around TanStack mutations
---

## Context
ALLOK8R runs React 19 with the React Compiler enabled. The compiler memoizes automatically at build time. Manual `useCallback` / `useMemo` around compiler-incompatible objects (TanStack Query mutation objects, freshly-computed objects with changing identity) fails lint with *"Existing memoization could not be preserved"*.

## Naive resource (what fails)
Training prior: "wrap everything expensive in `useMemo`, wrap every handler in `useCallback`." That's the pre-compiler idiom.

```tsx
// WRONG on ALLOK8R — lint error with React Compiler
const mutation = useMutation({ ... })
const handlePay = useCallback((id) => {
  mutation.mutate(id)
}, [mutation]) // compiler can't preserve — mutation object identity changes
```

The compiler rejects this and CI fails.

## Sophisticated resource (what works)
**Write plain functions. Let the compiler memoize.** Only keep manual `useCallback` / `useMemo` when:
- The function/value is passed to a child component that is NOT compiled (third-party, or explicitly opted out), AND
- The deps are stable primitives (not objects with drifting identity).

```tsx
// CORRECT — trust the compiler
const mutation = useMutation({ ... })
function handlePay(id) {
  mutation.mutate(id)
}
```

Rules:
1. Default: no manual memoization. The compiler handles it.
2. Manual memo is a red flag — justify in a comment (e.g., `// passed to uncompiled <ThirdPartyGrid>`).
3. If adding new memo on new code is flagged by review, the answer is usually remove, not refine the deps.

## Plausibility check
Before adding `useCallback` / `useMemo`, answer:
1. Is this function/value actually passed to an uncompiled boundary? If not, just write it inline.
2. Are the deps stable primitives, or do they include `mutation` / object-returning hook results? (If the latter, the compiler will reject it anyway.)

## Defusion trigger
Surface this p-prim when:
- A diff adds `useCallback` / `useMemo` wrapping a hook object (mutation/query/ref).
- Lint output contains "Existing memoization could not be preserved".
- A CI failure traces to a new manual-memo wrapper on otherwise-working code.
