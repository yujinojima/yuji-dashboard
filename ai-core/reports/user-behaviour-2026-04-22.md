# Operator Behaviour Report — 2026-04-22

**Window:** last 7 days (2 active days)
**Total prompts:** 79
**Composite score:** 4.2/10

## Scores

| Dimension | Score | Notes |
|-----------|------:|-------|
| Loop closure | 4/10 | 2/8 projects touched produced commits |
| Prompt clarity | 5/10 | 29% directive, 15% exploratory |
| Focus depth | 6/10 | longest block = 11 prompts on `general` (~536 min) |
| Context-switch cost | 2/10 | avg 21 switches/day |

## Attention distribution

| Project | Prompts |
|---------|--------:|
| `general` | 50 |
| `dashboard` | 14 |
| `trading` | 7 |
| `agents` | 2 |
| `telegram` | 2 |
| `social-media` | 2 |
| `allok8r` | 1 |
| `ralph` | 1 |

### Top context-switch pairs
- dashboard ↔ general — 19×
- general ↔ trading — 6×
- general ↔ social-media — 4×
- agents ↔ general — 3×
- general ↔ telegram — 3×

## Prompt mix

| Class | Count | Share |
|-------|------:|------:|
| descriptive | 33 | 42% |
| directive | 23 | 29% |
| exploratory | 12 | 15% |
| continuation | 11 | 14% |

## Git output

### root — 52 commits
- `fb44814` 2026-04-22 — feat(dashboard): persist layout server-side across restarts
- `8987f83` 2026-04-22 — feat(dashboard): Todo as a standalone card + Save-as-default button
- `9c1da61` 2026-04-22 — feat(dashboard): split Projects card into Network, Projects, Team
- `4f3a84e` 2026-04-22 — feat: social-media-manager toolkit scaffold + tradepractice watchdog
- `c69eb37` 2026-04-22 — feat(dashboard): Trends card adapts to width, inline past-day habit editor
- `3ae2ddd` 2026-04-22 — feat: reaction gate + champion-challenger tournament + external research scrapers
- `8f2f2c8` 2026-04-22 — feat(dashboard): 24-col grid + resize handles on every edge and corner
- `a8f4c90` 2026-04-22 — style(dashboard): make Level 3 grid span the full viewport
- `6b1370e` 2026-04-22 — feat(dashboard): Level 3 freeform grid editor (drag + resize)
- `cf9ed1e` 2026-04-22 — feat: swap live dry-run from YujiSmartMoneyStrategy to YujiSwarmStrategy
- … (+42 more)

### ALLOK8R — 3 commits
- `3f8432b` 2026-04-22 — merge: fix/announcement into main
- `bdf4f85` 2026-04-22 — merge: feat/notification-prefs-channels into main
- `adf9e77` 2026-04-18 — Fixed Announcement ticket 1-3 (refer to clickup)

### The-Life-Experiment — 0 commits

## Patterns

- **Broad surface, thin closure** — touched many projects but few produced commits. Consider narrowing active projects.
- **High context-switch cost** — averaging 21 project switches/day. Each switch erodes loop closure.

## Experiment for next week

**Cap active projects at 2 per day.** Pick the two most revenue-adjacent projects each morning; anything else goes to an "inbox" list and gets deferred. Measure: loop-closure ratio next week.
