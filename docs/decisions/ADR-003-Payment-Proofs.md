# ADR-003: Payment Proofs

- **Date:** 2026-07-17
- **Status:** Accepted

## Decision

Roovia stores payment proof attachments under bill-specific Firebase Storage paths and keeps the proof metadata on the expense participant document. Current uploads are PDF-only, while legacy image proof data remains readable.

## Why it was chosen

The review workflow needs a predictable file type and a stable place to attach proof metadata. PDF-only uploads make validation simpler, while the participant document keeps the proof state close to the settlement state.

## Alternatives considered

- allowing unrestricted image and document uploads
- storing proof metadata in a separate collection
- moving proof review outside the expense participant record

## Consequences

- proof uploads can be validated consistently
- participant records carry the review lifecycle
- legacy image proofs must still be parsed on read
- storage cleanup needs to remain tied to the proof revision

## Current status

Accepted and implemented in the current codebase.