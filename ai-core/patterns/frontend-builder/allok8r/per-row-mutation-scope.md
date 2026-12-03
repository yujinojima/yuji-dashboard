---
pattern: per-row-mutation-scope
agent: frontend-builder
project: allok8r
activates_when:
  paths:
    - "allok8r/src/**/*.tsx"
  symbols: ["useMutation", "isPending"]
  keywords: ["list", "row", "mutation", "isPending", "showToast"]
severity: high
source: progress.txt; recurring lost-per-row-feedback bug
---

## Context
ALLOK8R has many list views where each row triggers its own mutation (mark paid, send chase, approve release, etc.). The naive pattern centralises `useMutation` at the list level — which destroys per-row feedback.

## Naive resource (what fails)
```tsx
// WRONG — shared mutation hook at list level
function PaymentsList({ payments }) {
  const { mutate, isPending } = useMutation({ ... })
  return payments.map(p =>
    <Row key={p.id}>
      <Button onClick={() => mutate(p.id)} disabled={isPending}>Pay</Button>
    </Row>
  )
}
```

When the user clicks row 3's button, **every** row's button goes disabled (spinner on every row). The user can't tell which row was acted on. Worse: clicks at the bottom of a long list give no confirmation the click was registered. This is a recurring UX regression.

## Sophisticated resource (what works)
**Move the `useMutation` hook inside the row component.** Each row owns its own mutation state, so `isPending` isolates per row.

```tsx
// CORRECT — mutation hook scoped to the row
function PaymentRow({ payment }) {
  const { mutate, isPending } = useMutation({
    onSuccess: () => {
      showToast(`Payment for ${payment.manager.name} recorded`)
      queryClient.invalidateQueries({ queryKey: ['finance'] })
      queryClient.invalidateQueries({ queryKey: ['chase'] })
      queryClient.invalidateQueries({ queryKey: ['payments'] })
    },
    onError: (e) => showToast(e.message, 'error'),
  })
  return (
    <tr>
      <td>{payment.manager.name}</td>
      <td>
        <Button onClick={() => mutate(payment.id)} disabled={isPending}>Pay</Button>
      </td>
    </tr>
  )
}

function PaymentsList({ payments }) {
  return payments.map(p => <PaymentRow key={p.id} payment={p} />)
}
```

Rules:
1. Per-row mutations → hook lives in the row component. No exceptions.
2. Always pair with `showToast(...)` in `onSuccess` and `onError` so distant clicks confirm visibly.
3. Coordinate cache invalidation with the `react-query-keys` p-prim — payment mutations invalidate all three finance keys.

## Plausibility check
Before writing list-with-mutation code, answer:
1. Is my `useMutation` hook in the list component or in the row component? (If list, move it.)
2. Does each row's `isPending` affect only that row's button, or every row's?
3. Is there a `showToast` on success and error so the user sees confirmation regardless of scroll position?

## Defusion trigger
Surface this p-prim when:
- A commit adds `useMutation` at a list-parent component followed by `.map(row => ...)` that uses `isPending`.
- A bug report mentions "every button spinning" or "can't tell which row I clicked".
- A diff changes a Button's `disabled` prop based on a list-level `isPending`.
