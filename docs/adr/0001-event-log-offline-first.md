# ADR 0001: Local append-only event log as the source of truth

- Status: accepted
- Date: 2026-10-26

## Context

Athar records small acts many times a day (a wird done, a page reviewed, a dhikr session). It must work with no network, sync across a user's devices later, and support analytics we have not designed yet (lapse detection, rhythm by prayer window, Ramadan carry-over).

## Decision

Store every user action as an immutable event in a local SQLite table (Drift). Screens read projections computed from events. App code never updates or deletes an event; corrections are new events.

## Consequences

- Sync becomes a set union on event id, with no merge conflicts.
- Any new analytic can be computed over the full history.
- Projections are recomputed in Dart for now. When the log grows (years of use), we add materialized projection tables keyed by the last processed event, without changing the log.
- Storage grows linearly. At an estimated ~30 events/day, ten years is about 110k rows, which SQLite handles easily.
