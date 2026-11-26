# ADR-001: Billing Architecture

- **Date:** 2026-07-17
- **Status:** Accepted

## Decision

Roovia uses Firestore as the source of truth for expense creation, participant settlement, and bill status transitions, with billing logic centralized in the expense service.

## Why it was chosen

The current product needs an auditable household record, not a one-off payment flow. Firestore document writes and participant subcollections give Roovia a clear record of who owes what, who paid, and when the owner confirmed settlement.

## Alternatives considered

- putting billing entirely in Cloud Functions
- using a single flat document for all bill state
- treating billing as a generic payment workflow with no participant subcollection

## Consequences

- billing remains easy to reason about in the client and in the database
- the service layer must preserve deterministic document IDs and state transitions
- settlement and proof metadata stay attached to the expense record
- cross-user side effects still need notification fan-out

## Current status

Accepted and implemented in the current codebase.