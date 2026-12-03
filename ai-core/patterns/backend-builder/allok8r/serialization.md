---
pattern: supabase-serialization
agent: backend-builder
project: allok8r
activates_when:
  paths:
    - "allok8r/src/lib/db/**/*.service.ts"
    - "allok8r/src/lib/services/**"
    - "allok8r/src/app/api/**/route.ts"
  symbols: ["createServerClient", "createAdminClient", "serializeEvent", "serializeRelease"]
  keywords: ["supabase", "select", ".from(", "snake_case", "camelCase"]
severity: critical
source: progress.txt (ALLOK8R Codebase Patterns); recurring silent UI bug class
---

## Context
ALLOK8R reads from Supabase/PostgreSQL. Supabase's JS client returns rows with **snake_case** column names and **untyped** values (`Record<string, any>`). The frontend consumes **camelCase**. This p-prim applies to any service function that reads rows and returns them toward the UI, any API route wrapping a service call, and any new column added to an existing table.

## Naive resource (what fails)
"TypeScript will catch a shape mismatch" is the naive resource. It does not — Supabase returns `any`, so the field rename is invisible to `tsc`.

Recurring failure:
```ts
// service layer
export async function getRelease(id: string) {
  const { data } = await supabase.from('releases').select('*').eq('id', id).single()
  return data  // naive: return the row as-is
}

// UI
const release = useRelease(id)
release.onlineEnabled  // undefined — row shipped as online_enabled
```

The UI silently treats `release.onlineEnabled` as `undefined`. No error, no warning, no type complaint. Bug surfaces weeks later.

## Sophisticated resource (what works)
**Serialize at the service boundary, always.** Every service function that returns rows MUST map snake_case → camelCase before returning. The frontend never sees raw Supabase shapes.

Canonical pattern (from `allok8r/src/lib/db/event.service.ts`):
```ts
function serializeEvent(row: any): Event {
  return {
    id: row.id,
    createdAt: row.created_at,
    releaseId: row.release_id,
    onlineEnabled: row.online_enabled,
    // ... map every column explicitly
  }
}

export async function getEvent(id: string): Promise<Event | null> {
  const { data } = await supabase.from('events').select('*').eq('id', id).single()
  return data ? serializeEvent(data) : null
}
```

Rules:
1. One `serialize<Entity>()` function per table, co-located with the service.
2. **Explicit field mapping only.** Never `{ ...row }` or `JSON.parse(JSON.stringify(...))` — those pass through snake_case.
3. When adding a column: update schema.ts → regenerate types → **update the serializer in the same commit**. A column that lands without a serializer update is silently unreadable from the UI.
4. For FK joins that return arrays-for-many-to-one (`releases(id, name)` returns `[{id, name}]`), extract first element: `Array.isArray(x) ? x[0] : x` — Supabase PostgREST shape quirk.

## Plausibility check
Before writing service code, answer:
1. Is this function returning a Supabase row (or row-array) to code above the service layer? If yes, does a `serialize<Entity>()` function exist and is it being called?
2. If I'm adding a column: have I updated schema.ts AND the serializer AND the type definition in this commit?

## Defusion trigger
Surface this p-prim when:
- A commit touches a column name in schema.ts but no `serialize*` function in the same diff.
- UI-layer bug report mentions a field reading `undefined`.
- Fix commit only edits a React component to use snake_case field names (symptom of giving up on the boundary).
