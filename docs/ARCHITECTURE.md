# Athar architecture

Athar is offline‑first. Every act of worship the user records is an immutable **event** in a local append‑only log. Every screen reads **projections** computed from that log. Sync, analytics and new features all build on the same log.

## Why an event log

| Need | How the log serves it |
|---|---|
| Works with no network | The log lives in SQLite on the device; nothing waits on a server. |
| Conflict‑free sync across devices | Events are only appended, never edited. Two devices merge by union on event id. |
| Analytics that improve over time | A new insight (e.g. "your Thursday dip") is a new projection, computed retroactively over the user's whole history. |
| Undo without data loss | Undo is a compensating event (`wird.uncompleted`), so history stays truthful. |
| Privacy | The raw log never has to leave the device. Sync can be opt‑in and end‑to‑end encrypted later. |

## Layers (apps/mobile/lib)

```
domain/     Pure Dart. No Flutter, no I/O. Fully unit-tested.
  events/         Event envelope + typed payloads (sealed classes)
  prayer/         Prayer times and prayer-anchored scheduling
  awrad/          Wird definitions and their anchors
  consistency/    Consistency score, streaks, lapse (فتور) detection
  memorization/   Mushaf layout, page memory model, review planning
data/       Persistence. Drift (SQLite) database, event store, settings.
features/   Screens and their controllers (Riverpod).
core/       Theme, clock, ids, shared widgets.
```

Dependencies point inward: `features → data → domain`. `domain` imports nothing from the other layers, which keeps the rules testable in milliseconds.

## The event envelope

| Field | Type | Notes |
|---|---|---|
| `id` | UUID v7 | Time‑ordered, globally unique; the merge key for sync. |
| `type` | string | e.g. `wird.completed`, `page.reviewed`. Namespaced by feature. |
| `payload` | JSON | Typed in Dart by a sealed class per type. |
| `occurredAt` | UTC ms | When the act happened (may be back‑dated by the user). |
| `recordedAt` | UTC ms | When the device wrote it. |
| `localDate` | `YYYY-MM-DD` | The user's calendar day at the time, fixed at write. Days never shift when the user travels. |
| `deviceId` | string | Origin device, for sync and debugging. |
| `v` | int | Payload schema version, for upcasting old events. |

Rules: events are never updated or deleted by app code. A schema change adds a new `v` and an upcaster; old events stay as written.

## Prayer‑anchored time

Awrad are scheduled relative to prayers, not clock times: *after Fajr*, *15 minutes after Asr*, *60 minutes before Fajr*. A `PrayerAnchor(prayer, offset)` resolves against the day's computed prayer times, so reminders move with the sun all year. Prayer times are computed on device (`adhan_dart`) from the user's coordinates and chosen calculation method.

## Consistency, not volume

The headline metric is a 0–100 **consistency score** over the last 30 days:

- A day is **kept** when at least one wird was completed.
- `score = 100 × (0.7 × keptRatio + 0.3 × completionRatio)`, both weighted toward recent days (half‑life 10 days).
- A **lapse (فتور)** is a run of 3+ unkept days after two weeks with at least 7 kept days (so a regular weekly rest day does not hide one). The app answers a lapse with a small re‑entry plan, never with blame.

This rewards a small daily wird over a large irregular one, which is the product's founding principle.

## "My trace" analytics

All computed on device from the log (`domain/insights`):

| Insight | Rule |
|---|---|
| Year map | 52 Saturday-to-Friday weeks; each day 0–4 by share of awrad kept (memorization work alone keeps a day). |
| Daily rhythm | For each part of the day (after Fajr … before dawn), awrad kept ÷ awrad planned there, last 30 days. |
| Weak weekday | A weekday ≥ 20 points below the others over the last 8 weeks (needs 4 weeks of history). |
| Ramadan carry-over | Kept rate in the days after the last Ramadan ÷ kept rate during it, and the wird kept best. |
| Friday review | The last seven worship days: awrad kept, pages memorized and reviewed, the wird missed most, last intention. |

## Memorization model

Each mushaf page has a memory state inspired by FSRS:

- **Stability** `S` (days): the interval after which recall drops to 90%.
- **Retrievability** `R(t) = (1 + 19/81 · t/S)^(-0.5)`, so `R(S) = 0.9`.
- A review grades recall (again / hard / good / easy, derived from recitation mistakes) and updates `S`. Reviewing a page that was closer to forgotten earns a larger stability gain (spacing effect).
- A page is due when `R` falls below 0.9, i.e. `S` days after its last review.
- New memorization starts from one end of the mushaf only: An-Nas going back (Juz 'Amma first) or Al-Fatiha going forward. The next page is not stored; it is the first unmemorized page from that end, derived from the log. Pages elsewhere can only be recorded as known before.
- **Recitation (تسميع)** tests a page ayah by ayah, like a teacher: the page's first word is given, each further word is a hint, then the reciter reveals the ayah and marks it correct, hesitated or a mistake. An ayah that needed a hint is at best a hesitation. Mistakes and hesitations give the grade, and the review event lists the weak ayat, which are flagged in the reader and in the next recitation. Words are split from the verified text and rejoin to it exactly; a waqf sign never shows on its own.
- The mushaf map paints each page by its current `R`. The daily plan combines new memorization, near review (pages learned in the last 30 days) and far review (lowest `R` first, capped by daily capacity).

## Tadabbur journal

A reflection is tied to one ayah or a range in one surah (`note.written`). Editing writes `note.edited` and deleting writes `note.deleted`; the original stays in the log. `domain/tadabbur` folds them into the journal and provides:

- **Search** that folds Arabic spelling: harakat and tatweel are ignored, and أ/إ/آ, ى/ي and ة/ه match each other.
- **Themes**: user tags, normalized and deduplicated. The themes map draws the most used tags with lines between tags that met on the same note.
- **Related reflections**: other notes that share a theme, so one ayah leads to another.

Cards show the ayat from the verified text. The journal holds only the user's own words; it shows no tafsir. Tafsir will come only from a licensed source, cited.

## Books

`book.added`, `reading.logged` and `book.archived` build the shelf (`domain/books`): current books, then finished, then set aside. Reading a set-aside book brings it back. Stats count pages by worship day: this week, the last 30 days, and a daily pace over 14 days that includes days without reading, so the "done in N days" estimate stays honest. Logging any reading completes that day's reading awrad.

A benefit (`benefit.added`) is a card the user writes, with an optional question. It is reviewed Leitner-style (`benefit.reviewed`): remembering moves it up a box (1, 3, 7, 16, 35, 80, 180 days); forgetting sends it back to one day.

## Reminders and call-style alarms

Each wird has an `AlarmStyle`: none, notification, or call. `domain/alarms/alarm_plan.dart` turns the awrad and the next three worship days into concrete times (skipping past times and awrad already done), capped at 48 so iOS's 64-notification limit is never reached. Ids are stable per (day, wird), so rescheduling replaces rather than duplicates.

`alarmSyncProvider` reschedules whenever the awrad, the prayer settings or the day's completions change. On Android a call-style alarm uses the alarm audio stream, rings until answered (for up to a minute), and opens full screen over the lock screen (`USE_FULL_SCREEN_INTENT`, `showWhenLocked`). The app then shows `/call/:wird`; Answer opens `/wird/:wird`, Later snoozes for ten minutes (also from the notification while the app is closed).

## Backup and restore

Until sync exists, the user's trace lives only on their phone, so Settings can save it as one JSON file (`athar-backup-YYYY-MM-DD.json`) through the share sheet: the whole event log, the awrad and the settings that describe the user (place, calculation method, name, memorization plan). The device id is not included; restored events keep the id of the phone that wrote them.

Restoring merges rather than replaces: events are inserted by id and duplicates ignored, so restoring the same file twice adds nothing, and two phones' logs can be combined. The backup's awrad and settings replace the current ones. A file that is not a backup, is damaged, or comes from a newer format is refused whole. A returning user can restore from the welcome screen and skip setup.

## Content integrity

Quran text comes only from verified sources with checksums (see `packages/quran-data`). The app never generates, paraphrases or "summarizes" Quran text or tafsir. AI features, when added, retrieve from licensed tafsir sources and cite them.

## Later phases

- **Sync API** (`apps/api`, NestJS + PostgreSQL): stores encrypted event batches per user; devices pull events they have not seen. Companions and halaqa features read only the projections a user explicitly shares.
- **iOS AlarmKit**: on iOS the call-style alarm is currently a regular notification with Answer/Later actions. AlarmKit (iOS 26) will give it a full-screen alert that breaks through silent mode; it needs native Swift code and an Xcode build.
