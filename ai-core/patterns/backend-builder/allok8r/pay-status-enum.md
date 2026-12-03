---
pattern: pay-status-enum
agent: backend-builder
project: allok8r
activates_when:
  paths:
    - "allok8r/src/lib/db/**/*payment*"
    - "allok8r/src/app/api/**/payments/**"
    - "allok8r/src/app/**/finance/**"
  symbols: ["manager_payments", "payment_transactions", "status", "paid"]
  keywords: ["payment", "unpaid", "pay-status", "finance"]
severity: high
source: progress.txt; recurring UI-label-vs-DB-query confusion
---

## Context
ALLOK8R's payment system tracks manager payments, partial payments, and payment proof. The UI displays rollup labels ("Unpaid", "Paid in full") that do NOT correspond to database enum values. This p-prim applies to any code that queries payment state, writes payment records, or computes payment rollups.

## Naive resource (what fails)
"The status column has an enum, so I'll filter by status = 'unpaid'" — the naive resource. **There is no 'unpaid' value.**

Real pay-status enum:
```
pending | proof-uploaded | self-marked | partial | paid | verified
```

Writing `.eq('status', 'unpaid')` returns zero rows. The bug presents as "the unpaid list is empty but I know there are unpaid managers."

Second naive failure: using `manager_payments.status` as the source of truth for "cash collected." It isn't — `status` is a workflow marker, not an accounting field.

## Sophisticated resource (what works)
Two rules:

1. **"Unpaid" is a UI rollup, not a DB query.** Compute it as `paid_amount < amount_owed`. Never filter on a literal `'unpaid'` string:
   ```ts
   // compute in service layer, return rollup
   const unpaid = payments.filter(p => p.paid < p.amount)
   ```

2. **`manager_payments.paid` is the source of truth for cash collected.** It is the cached aggregate of `payment_transactions.amount` for that manager_payment. Always recalculate when a transaction is inserted:
   ```ts
   // after inserting a transaction
   const newPaid = transactions.reduce((sum, t) => sum + t.amount, 0)
   await supabase.from('manager_payments').update({ paid: newPaid }).eq('id', id)
   ```

Never trust `status` for "how much is collected." Use `paid`.

## Plausibility check
Before writing payment-related code, answer:
1. Am I filtering on `status = 'unpaid'` anywhere? (If yes, refactor — that string does not exist.)
2. Am I treating `status` as a numeric rollup (paid amount) or a workflow marker (current step)? Use the right column.

## Defusion trigger
Surface this p-prim when:
- A diff contains the literal string `'unpaid'` in a `.eq()`, `.filter()`, or `where` clause against payment tables.
- A finance-page bug report mentions "list is empty but shouldn't be" or "Paid total doesn't match transactions."
- A payment_transactions insert commit does not update `manager_payments.paid` in the same diff.
