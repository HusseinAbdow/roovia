# Payment System

Roovia’s payment flow centers on `house_expenses/{expenseId}` and the matching participant documents.

## Current flow

1. A leader creates an expense in the house expense service.
2. Participant records are created under `house_expenses/{expenseId}/participants/{userId}`.
3. A participant marks their share as paid and may attach proof files.
4. The owner reviews the proof and either approves or rejects it.
5. When all relevant participants are confirmed, the bill can settle.

## Payment proof behavior

- Proof uploads are currently PDF-only.
- Attachments are stored under `bills/{billId}/payments/{userId}/proofs/...`.
- The participant document stores proof metadata, revision, note, and review state.
- Legacy image proofs are still readable when older data exists.

## Status model

- `pending` before payment is submitted
- `paid` when the participant marks the bill as paid
- `confirmed` after the owner approves the proof or confirms the payment
- `rejected` is recorded in proof metadata when the owner rejects proof and the participant must resubmit

## Current constraints

- proof attachments are limited to three files
- each proof file must be under 12 MB
- proof files are deleted on rejection when possible
- notification documents are created for submission, approval, rejection, and settlement events

## Design intent

The payment system is designed for traceability, not speed of checkout. Roovia needs an auditable household record more than it needs a generic payment gateway abstraction.