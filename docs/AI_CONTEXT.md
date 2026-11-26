# AI Context

This document is the operating guide for future AI assistants working on Roovia.

## Product vision

Roovia is a shared-house operations platform. It should help houses discover each other, join safely, track costs, request payment, confirm proof, and keep everyone informed without manual chasing.

The product should stay focused on real roommate coordination problems. If a feature does not improve clarity, trust, reminders, settlement, or membership management, it is probably not worth adding yet.

## Architecture philosophy

- Prefer a service-first architecture.
- Keep screens thin and presentation-oriented.
- Put Firebase access, business logic, and side effects in services.
- Use models to normalize Firestore documents before they reach the UI.
- Keep Cloud Functions responsible for cross-user or scheduled work.
- Preserve backward compatibility when reading legacy data.

## Scalability expectations

Roovia should scale by keeping the core Firestore model predictable and by avoiding unnecessary fan-out in the client. Favor subcollections and bounded queries over ad hoc document sprawl. Keep deterministic IDs where duplicate writes would be harmful. Avoid assumptions that only work for a tiny dataset.

Analytics Phase 1 follows the same rule: derive insights from existing house data first, and only introduce a server-side analytics API later if the product outgrows client-side reads.

## Firestore optimization strategy

- Use small, purpose-built documents.
- Store participant, message, notification, and proof metadata near the thing it describes.
- Prefer clear ownership fields such as `leaderId`, `createdBy`, and `userId`.
- Keep unread state and proof review state on the smallest practical document.
- Use server timestamps for ordering and auditability.
- Avoid inventing new parallel collections when an existing one can carry the same meaning.

## Firebase cost-awareness

- Do not add always-on listeners unless the UI needs them.
- Prefer one canonical Firestore write that can be relayed by Cloud Functions over multiple client-side push paths.
- Keep reminder logic server-side and scheduled rather than polling from devices.
- Clean up replaced avatar and proof files when possible to avoid orphaned storage data.
- Be careful with broad collection scans when a targeted query or indexed path will do.

## Performance expectations

- The app should stay responsive on modest mobile devices.
- Long-running work belongs in services or functions, not in widget build methods.
- Keep navigation predictable and avoid blocking the UI during Firebase writes when a background path is acceptable.
- Favor incremental updates over full-screen rebuilds when the state is localized.

## Clean architecture expectations

- UI reads from services or streams, not from raw Firebase APIs directly unless a screen already owns a very small read-only surface.
- New feature logic should start in the existing domain service.
- If a feature crosses domains, decide the boundary first and document it.
- If the architecture changes, add or update an ADR before adding more feature code.

## Coding conventions

- Keep naming explicit and domain-oriented.
- Preserve current fallback parsing for older Firestore records when you touch a reader.
- Use deterministic notification IDs and stable document IDs where retries can happen.
- Prefer server timestamps over local clock fields for persisted state.
- Keep new code consistent with the existing Material 3 style and service organization.
- Do not move application logic into docs-only work.

## Things future AI assistants should avoid

- Do not duplicate documentation across multiple files.
- Do not invent features that are not in the codebase.
- Do not add a new notification path when the Firestore notification document already serves the same role.
- Do not add analytics rollup collections or duplicate financial data during Phase 1.
- Do not switch billing or proof logic to a new schema without updating the relevant ADR and docs.
- Do not remove legacy compatibility from readers unless the migration is complete.
- Do not create handover logs after every prompt; only create one when the session is explicitly ending or another AI is taking over.

## How new features should integrate

1. Identify the existing domain doc that the feature belongs to.
2. Reuse the current service layer when possible.
3. If the feature changes architecture, update or create an ADR in `docs/decisions/`.
4. Update the affected permanent doc in place.
5. Update `docs/ROADMAP.md` only if the future priority list changes.
6. Create a development handover log only when explicitly instructed to hand over the session.

## Permanent documentation rules

- Permanent documentation always reflects the current implementation.
- Permanent documentation is updated in place.
- Permanent documentation is never duplicated.

## ADR rules

- ADRs explain why architectural decisions exist.
- ADRs are updated only when the architecture changes.

## Roadmap rules

- The roadmap reflects future priorities.
- The roadmap is updated whenever priorities change.

## Development log rules

- Development logs are only created when explicitly requested.
- They are for AI handovers, not for every prompt.
- They are append-only and should not overwrite previous logs.

## Current roadmap summary

- finish the analytics-oriented dashboard work
- resolve placeholder UI surfaces when they become active product priorities
- tighten house deletion cleanup and remaining Firebase configuration gaps
- keep payment proof and notification flows backward compatible while the product evolves