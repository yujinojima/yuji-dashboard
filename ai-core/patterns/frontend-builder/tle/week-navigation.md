---
pattern: week-navigation
agent: frontend-builder
project: tle
activates_when:
  paths:
    - "The-Life-Experiment/pages/**"
    - "The-Life-Experiment/composables/**"
    - "The-Life-Experiment/components/**"
  symbols: ["useWeekNavigation", "useFetch", "definePageMeta"]
  keywords: ["week", "weekParam", "isCurrentWeek", "layout: 'app'"]
severity: high
source: progress.txt (TLE Codebase Patterns)
---

## Context
The-Life-Experiment (Nuxt 4 + Vue 3) has week-scoped views (workout log, habits, meals, weekly review). There's a canonical composable `useWeekNavigation()` and a standard layout pattern for app pages. This p-prim applies to any TLE page building a week-scoped feature or any page that should get the bottom tab bar.

## Naive resource (what fails)
Three naive resources recur:

1. **Rebuilding week navigation.** Copying date arithmetic from an existing page and reimplementing offset/next/previous. The project already has `useWeekNavigation()` — reimplementation drifts from the shared pattern.
2. **Non-reactive `useFetch` params.** Passing a plain object or a ref directly to `useFetch` — query params don't auto-refetch on change. Bug: user clicks "next week," URL updates, data doesn't.
3. **Missing layout metadata.** Building a new app page without `definePageMeta({ layout: 'app' })`. Page renders but the bottom tab bar disappears and navigation breaks.

## Sophisticated resource (what works)

1. **Use `useWeekNavigation()` for any week-scoped view.** It owns offset state, `weekParam` (for URL sync), `isCurrentWeek`, and next/previous. Never rebuild.
   ```ts
   const { weekParam, offset, isCurrentWeek, next, previous } = useWeekNavigation()
   ```

2. **Pass reactive query params via `computed()`**, not plain objects, so `useFetch` auto-refetches:
   ```ts
   const { data } = await useFetch('/api/workouts', {
     query: computed(() => ({ week: weekParam.value }))
   })
   ```

3. **All app pages declare the `app` layout**:
   ```ts
   definePageMeta({ layout: 'app' })
   ```
   Omitting this breaks the bottom tab bar and downstream navigation. It's a one-line requirement, easy to miss.

## Plausibility check
Before writing a TLE page, answer:
1. If this page is week-scoped: am I importing `useWeekNavigation()` or reimplementing it?
2. If this page uses `useFetch` with variable params: are the params wrapped in `computed(() => ({...}))`?
3. Is `definePageMeta({ layout: 'app' })` present?

## Defusion trigger
Surface this p-prim when:
- A TLE commit introduces week-offset date arithmetic outside `useWeekNavigation`.
- A TLE commit adds a `useFetch` call with non-reactive query params (plain object).
- A new TLE app page lands without `definePageMeta({ layout: 'app' })` and a bug follows.
