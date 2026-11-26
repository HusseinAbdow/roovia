# ADR-005: Firebase Storage

- **Date:** 2026-07-17
- **Status:** Accepted

## Decision

Roovia uses feature-scoped Firebase Storage namespaces for avatars and payment proofs, with legacy compatibility paths retained where older data still depends on them.

## Why it was chosen

Storage paths that mirror the product domains make rules, cleanup, and debugging simpler. Keeping profile images separate from bill proofs avoids ambiguous ownership and helps with targeted cleanup.

## Alternatives considered

- a single flat storage namespace for all uploads
- storing proof files outside Firebase Storage
- removing legacy paths immediately

## Consequences

- storage rules can stay feature-specific
- deletion logic can target the right file family
- older avatar and proof records remain readable during migration periods

## Current status

Accepted and implemented in the current codebase.