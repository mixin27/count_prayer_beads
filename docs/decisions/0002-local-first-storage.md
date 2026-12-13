# 0002: Local-first storage with drift (SQLite)

- **Status:** accepted
- **Date:** 2026-12-13

## Context
The app must never lose a count, work fully offline, collect no data, and later support sessions, routines, history queries (daily totals, streaks) and backup.

## Decision
Store everything in SQLite through `drift`. Write the live count on every tap. No backend in v1.

## Consequences
- Typed queries and versioned migrations from v1, so Pro features and backup can be added without a rewrite.
- Requires code generation (`build_runner`); generated files are committed.
- Any future sync or cloud backup is opt-in and built on top of this local database.
