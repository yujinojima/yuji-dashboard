---
pattern: react-query-keys
agent: frontend-builder
project: allok8r
activates_when:
  paths:
    - "allok8r/src/**/*.tsx"
    - "allok8r/src/**/*.ts"
  symbols: ["useQuery", "useMutation", "queryClient", "invalidateQueries", "setQueryData"]
  keywords: ["finance", "chase", "payments", "react-query", "tanstack"]
severity: high
source: progress.txt; recurring stale-rollup bug on Finance page
---

## Context
ALLOK8R uses TanStack Query (React Query) for server state. Finance-page rollups depend on three independent query key families that all need invalidation together when payment state changes. This p-prim applies to any mutation on payments, payouts, or allocations.

## Naive resource (what fails)
"I'll invalidate the query I'm reading from" — the naive resource. Invalidating only one key leaves stale data on any surface using the other two.

Known key families on Finance / Chase / Payments surfaces:
- `['finance', ...]` — Finance page rollups
- `['chase', ...]` — Chase list (unpaid follow-ups)
- `['payments', ...]` — individual payment detail views
- `['free-subs', eventId]` — free-subs per-event list

Failure mode:
```ts
// mutation updates a payment
onSuccess: () => {
  queryClient.invalidateQueries({ queryKey: ['payments'] })
  // Finance page shows stale paid/owing totals; Chase list still shows paid rows as chase candidates
}
```

## Sophisticated resource (what works)
Any mutation that changes payment/payout state must invalidate the full finance family:

```ts
onSuccess: () => {
  queryClient.invalidateQueries({ queryKey: ['finance'] })
  queryClient.invalidateQueries({ queryKey: ['chase'] })
  queryClient.invalidateQueries({ queryKey: ['payments'] })
}
```

For per-row list mutations, prefer optimistic `setQueryData` over list refetch to preserve per-row feedback:
```ts
queryClient.setQueryData(['payments', eventId], (prev: Payment[] | undefined) =>
  prev?.map(p => p.id === updated.id ? updated : p)
)
```

Paired rule: **per-row mutations belong inside the row component, not the list parent.** A shared mutation hook at the list level sets `.isPending` on every row's button, erasing per-row feedback. Keep the mutation hook scoped to the row. Always pair with `showToast(...)` in `onSuccess/onError` so clicks at the bottom of long lists confirm visibly.

## Plausibility check
Before writing a payment/payout mutation, answer:
1. Does `onSuccess` invalidate `['finance']`, `['chase']`, and `['payments']` together?
2. If this mutation is fired per-row in a list, is the `useMutation` hook inside the row component or the list parent?

## Defusion trigger
Surface this p-prim when:
- A diff invalidates only one of `['finance']` / `['chase']` / `['payments']` in a payment-mutation `onSuccess`.
- A bug report mentions "Finance totals don't match" or "paid row still in Chase list."
- A list component (rendering N rows) contains a top-level `useMutation` that drives per-row buttons.
