---
pattern: postgrest-null-filter
agent: backend-builder
project: allok8r
activates_when:
  paths:
    - "allok8r/src/lib/db/**/*.service.ts"
    - "allok8r/src/app/api/**/route.ts"
  symbols: [".gte(", ".lte(", ".lt(", ".gt("]
  keywords: ["date", "supabase", "postgrest", "filter"]
severity: high
source: progress.txt; dashboards silently dropping TBD-dated events
---

## Context
ALLOK8R has events, announcements, and payments with nullable date columns. Dashboards often filter "on or after today" to show upcoming items. Supabase/PostgREST's `.gte()` **silently drops NULL values** — rows with a TBD / unscheduled date disappear from the dashboard. This p-prim applies to any query filter on a nullable date column.

## Naive resource (what fails)
```ts
// WRONG — drops null-dated rows
await supabase.from('events')
  .select('*')
  .gte('date', today)
```

If `date` is nullable (TBD events), those rows vanish. The bug presents as "some events aren't showing up on the dashboard" and is hard to trace because SQL itself does the silent filter.

## Sophisticated resource (what works)
When filtering a nullable date column and the null rows should be included (which they usually should on an "upcoming" dashboard), use the PostgREST `.or()` syntax:

```ts
await supabase.from('events')
  .select('*')
  .or(`date.gte.${today},date.is.null`)
```

Rules:
1. Any bare `.gte` / `.lte` / `.gt` / `.lt` on a nullable column should be flagged.
2. Reviewer response: ask whether null rows should be included. If yes, require `.or(...,col.is.null)`.
3. Prefer keeping this decision in the service layer, not the API route, so the query is reusable.

## Plausibility check
Before writing a date filter, answer:
1. Is the column nullable? (Check the schema — most ALLOK8R date columns are.)
2. Do I want TBD / unscheduled rows included in this result? If yes, am I using `.or(...,col.is.null)`?

## Defusion trigger
Surface this p-prim when:
- A diff contains `.gte('date', ...)` / `.lte('date', ...)` on any ALLOK8R nullable date column.
- A bug report mentions "undated" or "TBD" events not appearing on a dashboard.
- A fix commit adds a separate query for null-dated rows (symptom of not knowing about `.or(...)`).
