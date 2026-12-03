---
pattern: drizzle-migration-workflow
agent: backend-builder
project: allok8r
activates_when:
  paths:
    - "allok8r/src/lib/db/schema.ts"
    - "allok8r/src/lib/db/migrations/**"
    - "allok8r/supabase/migrations/**"
  keywords: ["drizzle-kit", "migration", "CREATE TABLE", "ALTER TABLE", "RLS", "row level security"]
severity: high
source: progress.txt; recurring schema-drift and missing-RLS bugs; historical migrations 0005–0007 never applied to Supabase
---

## Context
ALLOK8R uses Drizzle ORM with PostgreSQL (Supabase). Migrations live in `src/lib/db/migrations/`. This p-prim applies to any schema change, new table, new column, or new index. There are three recurring failures this codebase has paid for repeatedly.

## Naive resource (what fails)
Three naive resources recur:

1. **"`drizzle-kit generate` will create the migration."** In this project's CI / non-TTY environment it fails silently. Running it in a subshell produces no migration file and no error — you think the migration was created, it wasn't.
2. **"Drizzle emits RLS for me."** It does not. New tables land without `ALTER TABLE ... ENABLE ROW LEVEL SECURITY`. The table ships readable/writable by anyone with the anon key. This has happened multiple times.
3. **"Schema.ts and the live DB are in sync."** They aren't. Migrations `0005–0007` were written but never applied to Supabase — `trackers` runs on an old schema (`person_id`, `entries`) and `ticket_requests` lacks `org_id` / `reason`. Writing code against the current `schema.ts` produces PostgREST errors like "column not found in schema cache."

## Sophisticated resource (what works)

1. **Write migration SQL by hand.** Don't rely on `drizzle-kit generate` here. Copy the shape from an existing migration file. Always use `IF NOT EXISTS` for new tables, columns, and indexes so re-running is idempotent.
   ```sql
   CREATE TABLE IF NOT EXISTS widgets (
     id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
     created_at timestamptz NOT NULL DEFAULT now(),
     ...
   );

   CREATE INDEX IF NOT EXISTS widgets_created_idx ON widgets(created_at);
   ```

2. **Append RLS explicitly to every new-table migration.** No new table ships without it:
   ```sql
   ALTER TABLE widgets ENABLE ROW LEVEL SECURITY;

   CREATE POLICY "read own org widgets" ON widgets FOR SELECT
   USING (org_id = (SELECT current_org_id()));
   -- ... and policies for INSERT / UPDATE / DELETE as required
   ```

3. **Before touching a table in code, verify the migration has been applied.** Check:
   ```bash
   psql "$DATABASE_URL" -c "\d+ <table_name>"    # columns live in DB?
   ls src/lib/db/migrations/                      # which files exist?
   ```
   If schema.ts shows columns that the live DB doesn't have, the migration is unapplied. Running `drizzle-kit migrate` (or manual SQL via Supabase SQL editor) must happen before the feature code lands.

## Plausibility check
Before writing schema / migration code, answer:
1. Am I relying on `drizzle-kit generate` to produce this file? (If yes, expect it to silently fail — write the SQL by hand.)
2. Is this a new table? If yes, does the migration include `ALTER TABLE ... ENABLE ROW LEVEL SECURITY` + the policy set?
3. Have I confirmed the migration is applied to Supabase, not just checked in? (If I'm about to call `supabase.from('<new-table>')`, the table needs to exist in the live DB.)

## Defusion trigger
Surface this p-prim when:
- A commit touches `schema.ts` without a corresponding `migrations/` file in the same diff.
- A new migration creates a table without an `ENABLE ROW LEVEL SECURITY` line.
- An error log contains "column ... not found in schema cache" or "relation does not exist".
- A fix commit is only editing application code to match stale DB shape (symptom of unapplied migration).
