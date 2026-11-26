# ADR-004: Reminder Automation

- **Date:** 2026-07-17
- **Status:** Accepted

## Decision

Roovia runs reminder automation from a scheduled Cloud Function instead of client-side timers.

## Why it was chosen

Bills need reminders even when no device is active. A scheduled server job is more reliable than app-local scheduling and keeps reminder logic detached from UI lifecycle issues.

## Alternatives considered

- local device timers
- manual reminder triggering from the UI
- push reminders from multiple client paths

## Consequences

- reminder logic must stay efficient enough for scheduled scans
- the expense document needs reminder metadata
- the system can deliver reminders even when users are offline

## Current status

Accepted and implemented in the current codebase.