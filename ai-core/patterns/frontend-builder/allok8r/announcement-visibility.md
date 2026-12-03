---
pattern: announcement-visibility
agent: frontend-builder
project: allok8r
activates_when:
  paths:
    - "allok8r/src/components/**/announcement*"
    - "allok8r/src/components/**/notification*"
    - "allok8r/src/lib/utils/announcements.ts"
    - "allok8r/src/app/**/page.tsx"
  symbols: ["isActiveForViewer", "announcement", "audience"]
  keywords: ["announcement", "visibility", "audience", "scheduled_at", "expires_at"]
severity: critical
source: progress.txt; prior leak — old notification code treated audience='managers' as visible to TLs
---

## Context
ALLOK8R has announcements, notifications, and role-scoped feeds. All of these must filter on **audience**, **scheduled_at**, and **expires_at** together. This p-prim applies to any viewer-facing surface that displays announcements or notifications (dashboard banner, notification bell, future feeds).

## Naive resource (what fails)
"Filter by role" reads as a simple boolean check. The naive pattern writes an inline filter:

```tsx
// WRONG — ad-hoc visibility check
const visible = announcements.filter(a =>
  a.audience === role || a.audience === 'all'
)
```

This fails in three ways:
1. **Audience enum drift** — when a new audience value ships, the ad-hoc filter quietly excludes it. Example that already happened: `audience='managers'` was treated as visible to `tl` (team-lead) by old code.
2. **No schedule filter** — `scheduled_at` in the future, still displayed.
3. **No expiry filter** — expired announcements linger.

## Sophisticated resource (what works)
**All viewer-side visibility checks go through `isActiveForViewer()`** in `@/lib/utils/announcements`. It enforces scheduled_at, expires_at, and the audience enum together.

```tsx
import { isActiveForViewer } from '@/lib/utils/announcements'

const visible = announcements.filter(ann =>
  isActiveForViewer(ann, role, { strictAudience: true, now })
)
```

Rules:
1. Any new surface that displays announcements or notifications MUST call `isActiveForViewer`. No exceptions for "just a quick preview" or admin panels.
2. `strictAudience: true` unless there is a documented reason for permissive matching — default to strict.
3. Reviewer (`code-reviewer` / `typescript-reviewer`) flags ad-hoc role/audience filtering as **CRITICAL** — a leak, not a style issue.

## Plausibility check
Before writing visibility code, answer:
1. Am I filtering announcements/notifications by audience? If yes, am I calling `isActiveForViewer()` or did I roll my own filter?
2. Does my filter enforce scheduled_at AND expires_at, or just audience?

## Defusion trigger
Surface this p-prim when:
- A commit adds a `.filter(a => a.audience === ...)` or similar inline audience match.
- A bug report mentions an announcement showing to the wrong role or past its expiry.
- A new audience value is added to the enum without a corresponding `isActiveForViewer` update.
