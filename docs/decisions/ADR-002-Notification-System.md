# ADR-002: Notification System

- **Date:** 2026-07-17
- **Status:** Accepted

## Decision

Roovia uses Firestore notification documents as the canonical notification record, with FCM used as a delivery layer and local notifications used for foreground/background display inside the app.

## Why it was chosen

Firestore gives Roovia a durable in-app inbox, unread tracking, and replayable state. FCM alone would not provide a reliable user-visible record. The combined approach keeps the record in Firestore while still delivering pushes.

## Alternatives considered

- FCM-only notifications
- client-only in-app notifications without push relay
- a separate notification backend outside Firestore

## Consequences

- Firestore notification documents must remain stable and readable
- the app must maintain FCM tokens on user profiles
- Cloud Functions are required to relay pushes from canonical docs
- unread counts can be derived from Firestore state

## Current status

Accepted and implemented in the current codebase.