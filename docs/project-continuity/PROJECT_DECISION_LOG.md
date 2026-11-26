# Roovia — Project Decision Log

**Canonical location:** `docs/project-continuity/`
**Purpose:** durable record of project decisions, with honest status.
**Last updated:** 2026-11-26 (D-020 added; previous update 2026-11-15)

## Status vocabulary (use only these)

| Status | Meaning |
| --- | --- |
| `PROPOSED` | Suggested; **not** agreed by the owner |
| `DISCUSSED` | Talked through; **no** commitment made |
| `APPROVED` | Owner explicitly agreed; may or may not be built yet |
| `IMPLEMENTED` | Written into the codebase and committed |
| `VERIFIED` | Implemented **and** evidenced by tests/inspection |
| `REJECTED` | Explicitly declined |
| `SUPERSEDED` | Replaced by a later decision (name the replacement) |

**Rules**
- A suggestion never becomes `APPROVED` without explicit owner agreement.
- `IMPLEMENTED` requires a commit or source evidence; `VERIFIED` requires test/inspection evidence recorded here.
- Historical entries are append-only; corrections are added as new entries, not silent edits.

---

## D-001 — Service-first architecture with Firestore as source of truth

- **Date:** 2026-07-17 (documented in ADR-001; practiced earlier)
- **Subject:** where business logic and billing state live
- **Context:** screens were accumulating Firebase calls; billing needed an auditable record.
- **Alternatives:** logic in widgets; billing entirely in Cloud Functions; one flat document per bill.
- **Decision:** screens are presentation-only; all Firebase/business logic lives in `lib/services/`; Firestore documents are the billing source of truth.
- **Reasoning:** auditable household record, reusable logic, testable state transitions.
- **Consequences:** every feature must start in the matching service; rules/functions/UI must change together.
- **Approval status:** `APPROVED` (ADR-001)
- **Implementation status:** `VERIFIED` — services/models layout confirmed in source, 2026-11-15.

## D-002 — Firestore notification documents are canonical; FCM is delivery only

- **Date:** 2026-07-17 (ADR-002)
- **Subject:** notification architecture
- **Context:** need a durable in-app inbox plus push delivery.
- **Alternatives:** FCM-only; client-only in-app list; separate notification backend.
- **Decision:** `user_notifications/{uid}/notifications/{nid}` is the record; a Cloud Function relays to FCM; local notifications handle foreground/background display.
- **Reasoning:** replayable, countable, mark-read state survives device loss; pushes are an optimization.
- **Consequences:** deterministic notification IDs; never add a second push path; `pushSentAt`/`pushFailedAt` metadata on docs.
- **Approval status:** `APPROVED` (ADR-002)
- **Implementation status:** `VERIFIED` — `firestore.rules` notification envelope + `sendPushOnUserNotification`, inspected 2026-11-15.

## D-003 — Payment proofs are PDF-only (legacy images stay readable)

- **Date:** 2026-07-17 (ADR-003)
- **Subject:** proof attachment format
- **Context:** review consistency vs upload flexibility.
- **Alternatives:** unrestricted images/docs; proofs in a separate collection.
- **Decision:** new uploads are PDF only (≤ 3 files, ≤ 12 MB each) under `bills/{billId}/payments/{userId}/proofs/`; metadata lives on the participant document; legacy image proofs remain readable.
- **Reasoning:** predictable review, simpler validation, stable archive.
- **Consequences:** rejection deletes files best-effort; readers must keep legacy parsing.
- **Approval status:** `APPROVED` (ADR-003)
- **Implementation status:** `VERIFIED` — `storage.rules` + `expense_service`, inspected 2026-11-15.

## D-004 — Reminder automation runs as a scheduled Cloud Function

- **Date:** 2026-07-17 (ADR-004)
- **Subject:** where reminders are triggered
- **Context:** bills need reminders with no device active.
- **Alternatives:** local device timers; manual UI triggers.
- **Decision:** `processBillReminders` on Pub/Sub `every 1 hours`, with reminder windows and cooldown counters on the expense document.
- **Reasoning:** works while the app is closed; detached from UI lifecycle.
- **Consequences:** reminder metadata must stay on `house_expenses`; scans must stay cheap.
- **Approval status:** `APPROVED` (ADR-004)
- **Implementation status:** `VERIFIED` — export present in `functions/index.js`, inspected 2026-11-15. (Live schedule not verified.)

## D-005 — Feature-scoped Storage namespaces

- **Date:** 2026-07-17 (ADR-005)
- **Subject:** Storage path layout
- **Context:** avatars and proofs need clear ownership for rules and cleanup.
- **Alternatives:** one flat namespace; proofs outside Firebase Storage.
- **Decision:** `users/{uid}/profile/**`, `bills/.../proofs/**`, legacy `profile_images/{uid}/**` retained; `house_images/**` kept as scaffolding only.
- **Reasoning:** targeted rules and cleanup; simpler debugging.
- **Consequences:** `house_images` remains permissive and unfunded — do not build on it without tightening rules.
- **Approval status:** `APPROVED` (ADR-005)
- **Implementation status:** `VERIFIED` — `storage.rules`, inspected 2026-11-15.

## D-006 — Analytics Phase 1 is read-only with no rollups

- **Date:** 2026-07-17
- **Subject:** analytics data strategy
- **Context:** a financial dashboard was the next milestone; duplicate financial data would risk divergence.
- **Alternatives:** analytics collections/rollups; server-side aggregation API in Phase 1.
- **Decision:** `AnalyticsService` derives insights from existing `house_expenses`, participants, `houses`, and `users` only. No new collections, no Cloud Function aggregation.
- **Reasoning:** small, honest foundation; avoids fake precision and dual sources of truth.
- **Consequences:** reads scale with house data; a Phase 2 API may be needed later without rewriting presentation.
- **Approval status:** `APPROVED` (recorded in `docs/changelog/2026-07-17-session-01.md`)
- **Implementation status:** `VERIFIED` — `analytics_service.dart` + passing Dart tests, 2026-11-15.

## D-007 — Trusted public projections (`user_profiles`, `house_public`) with client reads only

- **Date:** 2026-10-15 → 2026-10-21 (commits `cf302d3`, `8b9e5ca`, `37f7344`)
- **Subject:** how cross-user public data is produced
- **Context:** clients must not be able to read private `houses`/`users` documents for discovery or name resolution, and must not be able to forge public data.
- **Alternatives:** keep reading private docs from clients (rejected — leaks address/members/tokens); allow client dual-writes (rejected — cannot force atomicity or cascading deletes).
- **Decision:** backend triggers (`syncUserPublicProfile`, `syncHousePublic`) project explicit field allowlists into `user_profiles/{uid}` and `house_public/{houseId}` from **current committed state** inside a transaction; rules allow signed-in **read only**, no client create/update/delete.
- **Reasoning:** idempotent under redelivery/reordering; clients cannot publish impersonating names, unverified usernames, or stale member counts.
- **Consequences:** the triggers must be deployed before the client relies on projections; Admin SDK bypasses rules; deleting `users/{uid}` does not delete `user_profiles/{uid}`.
- **Approval status:** `APPROVED` (security work stream)
- **Implementation status:** `VERIFIED` — rules comments + `functions/housePublic.js` / `functions/publicProfile.js` + `test/house_public_test.js`, `test/public_profile_sync_test.js`, inspected 2026-11-15. **Deployment of the triggers not verified** (source headers say "NOT deployed").

## D-008 — Cross-user name resolution migrated from `users` to `user_profiles`

- **Date:** 2026-10-30 (commits `df4a4b0`, `660b14d`, `6e4a90d`, `ea2c936`)
- **Subject:** where member/payer/notification display names come from
- **Context:** `4da1089`-era hardening makes private `users/{uid}` unreadable to other users.
- **Alternatives:** keep reading private user docs (rejected — requires list/get of others' private data); denormalize names everywhere (rejected — stale data).
- **Decision:** member names, expense payer names, user screens, and expense **notification** names resolve from `user_profiles`.
- **Reasoning:** single public source; private document stays private.
- **Consequences:** name freshness depends on the projection trigger; empty/`''` username sentinel must be handled by readers.
- **Approval status:** `APPROVED` (part of the security work stream)
- **Implementation status:** `VERIFIED` — `user_profile_public_test.dart`, `expense_payer_profile_test.dart`, `expense_notification_profile_test.dart` passing 2026-11-15.

## D-009 — Private `users/{uid}` document hardening

- **Date:** 2026-11-02 (commit `4da1089`)
- **Subject:** access rules for the private profile document
- **Context:** any signed-in user could previously read any user document (email, FCM token, storage paths).
- **Alternatives:** redact fields but keep broad reads (rejected — token/email exposure); move all profile data to `user_profiles` immediately (rejected — too large a migration at once).
- **Decision:** `users/{uid}` → `allow get: if isSelf(uid)`; `allow list: if false`; create restricted to an exact key allowlist with `username == ''`; update restricted to presentation fields + FCM registration; `allow delete: if false`.
- **Reasoning:** least privilege; identity/username/rating/membership become server-owned; no client account deletion path yet.
- **Consequences:** cross-user features must use `user_profiles` (see D-008); a future deletion flow must be an Admin-SDK backend that also cleans membership, expenses and FCM.
- **Approval status:** `APPROVED` (security work stream)
- **Implementation status:** `VERIFIED` — rules inspected 2026-11-15; `privacy_rules_test.js` exists (not re-run this session).

## D-010 — Trusted username service (Callables) with a fail-closed migration gate

- **Date:** 2026-10-16 → 2026-10-20 (commits `a642e2d`, `0262999`, `f42ae89`)
- **Subject:** how usernames are claimed and renamed
- **Context:** client-side uniqueness checks cannot prevent races or legacy collisions.
- **Alternatives:** client batch writes with `getAfter` rules (evaluated in `username_rules_test.js`; rejected for squatting/race gaps); availability queries (rejected — never authoritative).
- **Decision:** `usernames/{normalized}` documents are the authority; `claimUsername` / `changeUsername` Callables run transactions with a bounded legacy-holder scan (limit 5 → fail closed) and mirror writes; every call first requires `config/usernameService` to exist with `enabled: true`.
- **Reasoning:** no unlimited squatting, no silent legacy collision, no client-side uniqueness decisions.
- **Consequences:** with the gate absent/false (current production state) **all claims are denied** and the app shows a maintenance message; the username stays unchanged. No Auth `onCreate` trigger yet.
- **Approval status:** `APPROVED` for implementation; **gate enablement `PROPOSED` only — NOT approved**
- **Implementation status:** `VERIFIED` in source + `username_service_test.dart` / `username_service_test.js` passing 2026-11-15. **Gate state: OFF. Do not enable without separate approval.**

## D-011 — Invitation joining moves to a trusted Callable (`joinByInvite`)

- **Date:** 2026-10-15 (commit `ac5576b`)
- **Subject:** invite-code resolution
- **Context:** client-side invite joining queried private `houses` and could scan the collection.
- **Alternatives:** client query with rules restrictions (still leaks/scans); normalized fallback scans (explicitly rejected).
- **Decision:** authenticated `joinByInvite` Callable resolves the code via Admin SDK, enforces capacity/membership/duplicate rules transactionally, and returns only `{requestId, houseId, houseName, status}`. Codes are `^[A-Z2-9]{4,8}$`, matched exactly.
- **Reasoning:** no collection scans, no private-field leakage, deterministic concurrency.
- **Consequences:** the client path must call the Callable; leader approval still re-checks capacity.
- **Approval status:** `APPROVED` (security work stream)
- **Implementation status:** `IMPLEMENTED` + `VERIFIED` locally (`invites_test.js`). **Deployment: header says "NOT deployed."**

## D-012 — Android staging/production Firebase isolation

- **Date:** 2026-11-02 (commit `d1423d9`)
- **Subject:** how the app selects a Firebase project
- **Context:** a single hardcoded production project makes testing risky.
- **Alternatives:** separate branches per environment (rejected — drift); runtime environment picker (rejected — misconfiguration risk).
- **Decision:** Android flavors `staging`/`production` + `FIREBASE_ENV` Dart define + centralized `lib/firebase_environment.dart` that asserts the expected project id (`roovia-staging` / `roovia-app`), with a Gradle `taskGraph` guard that **fails the build** on flavor/env mismatch. Staging options are intentionally `null` until `roovia-staging` exists.
- **Reasoning:** fail-closed configuration; one selection point; environment names cannot silently diverge.
- **Consequences:** staging builds cannot succeed until the staging project + `google-services.json` + `firebase_options_staging.dart` are generated; default env with no dart-define is `staging`.
- **Approval status:** `APPROVED` (build work stream)
- **Implementation status:** `VERIFIED` — source + `firebase_environment_test.dart` (7 tests) passing 2026-11-15. **Builds not re-run this session.**

## D-013 — Early-access pilot strategy (neighbor pilot before full completion)

- **Date:** discussed on/before 2026-11-15
- **Subject:** product distribution strategy
- **Context:** the previous plan emphasized completing the application before distributing it to users. The owner has temporary test accounts and houses in `roovia-app` and considers them disposable test records — but **no data may be deleted without inspection and approval**.
- **Alternatives:**
  - (A) keep "finish first, then distribute" (previous plan)
  - (B) invite a small group of neighbors now; iterate on real usage while development continues
  - (C) create `roovia-staging` first, then pilot there
- **Decision:** **NOT DECIDED.** Direction (B) is the owner's current inclination and is recorded as `DISCUSSED / PROPOSED`.
- **Reasoning (proposed):** real usage feedback beats internal guessing; iterative usability fixes; stable updates later.
- **Open risks / questions that must be resolved before approval:**
  1. **Pilot user data protection** — what is backed up, how often, and what is the restore path?
  2. **Does `roovia-app` become both the pilot environment and the long-term production environment?** If yes, pilot experiments run against the only production data set.
  3. **Backup strategy** — none documented today. Export/backup cadence unknown (`UNKNOWN`).
  4. **Privacy and consent** — no consent flow, privacy policy, or data-handling notice exists.
  5. **Account deletion** — rules explicitly deny client delete; no Admin-SDK deletion backend exists (users cannot delete themselves today).
  6. **Release/update process** — release builds are debug-signed; no store/distribution/update channel is configured.
  7. **Data schema compatibility** — pilot users create real data while schemas still evolve (legacy field names still read; projections still being deployed).
  8. **Whether staging remains necessary** — if `roovia-app` is the pilot, is `roovia-staging` still worth creating (D-012 would then be dormant)?
  9. **Username gate** — pilot users would hit "usernames temporarily unavailable" while the gate is off (D-010).
- **Consequences if approved as-is:** real users on an environment that mixes test records and pilot data; no automated backups; no consent artifact; no self-service deletion.
- **Approval status:** `DISCUSSED / PROPOSED` — **not approved**
- **Implementation status:** none. **No data, configuration, or code changes made.**

## D-014 — Distribution-first sequencing: finish app before user distribution

- **Date:** earlier project plan (pre-2026-11-15)
- **Subject:** whether to distribute before completion
- **Decision:** previously, complete the application before distributing to users.
- **Current status:** `DISCUSSED` — under review because of D-013. **Not yet `SUPERSEDED`**; it only becomes superseded if/when D-013 is approved.
- **Implementation status:** n/a.

## D-015 — UI/brand/design-system direction

- **Date:** discussed on/before 2026-11-15
- **Subject:** visual identity and UI work order
- **Context:** the owner wants to prioritize UI/UX quality.
- **Alternatives:** continue feature-first work; adopt an external design kit wholesale.
- **Proposed work order (owner's stated priority):** 1) complete UI/UX audit → 2) Roovia logo and brand identity → 3) design system → 4) onboarding screens → 5) dashboard redesign → 6) core screen redesign → 7) visual consistency and polish.
- **Recommendation under discussion:** a modern, premium visual direction with friendly social characteristics (recommended by ChatGPT).
- **Approval status:** `PROPOSED` — the recommendation is **not** an approved final design decision; the owner has **not** finalized the visual identity.
- **Implementation status:** none.

## D-016 — Standing constraint: username gate stays disabled

- **Date:** standing rule ( reaffirmed 2026-11-15)
- **Decision:** the username migration gate (`config/usernameService.enabled`) must remain **OFF** until separately and explicitly approved.
- **Reasoning:** enabling it prematurely risks legacy username collisions; the audit/backfill must land first.
- **Approval status:** `APPROVED` (standing)
- **Implementation status:** `VERIFIED` — gate absent/false in production per `functions/usernames.js` design; no change made.

## D-017 — Standing constraint: no push, no deploy, no data deletion without explicit approval

- **Date:** standing rule (reaffirmed 2026-11-15)
- **Decision:** pushing commits, deploying rules/functions, deleting data, running migrations, branch surgery, and stash operations all require explicit owner approval. Unrelated working-tree modifications and existing stashes are preserved untouched.
- **Approval status:** `APPROVED` (standing)
- **Implementation status:** `VERIFIED` — no such operations performed during the 2026-11-15 audit.

## D-018 — Platform priority: Android before iOS

- **Date:** standing rule (reaffirmed 2026-11-15)
- **Decision:** Android is the priority platform; iOS/desktop/web Firebase configuration is out of scope until the owner says otherwise.
- **Reasoning:** `firebase_options.dart` only configures Android; release tooling targets Android.
- **Approval status:** `APPROVED` (standing)
- **Implementation status:** `VERIFIED` — non-Android targets throw `UnsupportedError`.

## D-019 — Canonical documentation location

- **Date:** 2026-11-15
- **Subject:** where continuity documentation lives
- **Context:** documentation was scattered: a tracked root `docs/PROJECT_MASTER_CONTEXT.md` (2026-07-01), untracked topic docs (2026-07-17), legacy markdown, and root-level context files.
- **Alternatives:** keep multiple parallel master docs (rejected — duplication and drift); delete old docs (rejected — historical value and "preserve existing files" rule).
- **Decision:** `docs/project-continuity/` holds the five canonical documents. Topic docs in `docs/` remain the detailed reference for their subject. `docs/PROJECT_MASTER_CONTEXT.md` and `docs/legacy-markdown/` are **historical**. Conflicts are corrected in place and logged.
- **Approval status:** `APPROVED` (owner instruction, Phase 2D.14)
- **Implementation status:** `IMPLEMENTED` — created 2026-11-15; `VERIFIED` pending the continuity audit in the final report.

## D-020 — Product Owner task authorization and development continuation protocol

- **Date:** 2026-11-26
- **Subject:** who authorizes development work, how a task proceeds, and when work must stop
- **Context:** work had been sequenced session-by-session by AI assistants using recommendations in `PROJECT_CURRENT_STATE.md` and roadmap items. That left the boundary between *planning* and *authorization* implicit, and there was no defined stopping point or mandatory owner review between tasks — a risk now that an additional developer has collaborator access.
- **Alternatives:** (a) keep session-driven sequencing with implicit approval (rejected — no explicit owner gate, easy to start unassigned work); (b) let roadmap/decision-log items authorize themselves once written down (rejected — proposals are not approvals); (c) a formal stage-gate where the Product Owner assigns exactly one task at a time and reviews every PR before integration (chosen).
- **Decision:** all development follows `ASSIGN → PLAN → IMPLEMENT → TEST → SUBMIT PR → STOP → OWNER REVIEW → OWNER INTEGRATES → OWNER AUTHORIZES NEXT TASK`. Exactly one task is authorized at a time; work stops on the exact line `TASK COMPLETED — AWAITING PRODUCT OWNER REVIEW`; only the Product Owner integrates and only the Product Owner can authorize the next task. Weekly planning produces **candidates, not approvals** — roadmap items, `PROPOSED`/`DISCUSSED` decisions, and "next task" notes in the documentation are **not** authorization. Owner change requests re-enter the *same* task; unexpected discoveries are reported and queued, never fixed inside the current scope. The task assignment itself authorizes that task's commit and PR-branch push; D-017 continues to govern every other push, deploy, deletion, or branch operation.
- **Reasoning:** one task at a time keeps scope reviewable and diffs small; a mandatory stop prevents scope creep and "while I am here" changes; owner-only integration keeps the reviewed branch authoritative; separating planning from assignment keeps unapproved proposals from quietly becoming work.
- **Consequences:** agents and developers must refuse to start work without an explicit `ASSIGN`, even when a document recommends a "next task". Completion reports become the review artifact. The lifecycle is recorded in `PROJECT_OPERATING_SYSTEM.md` §16 and summarized in root `AGENTS.md`. Existing approval rules (§5) and D-016/D-017/D-018/D-019 are unchanged and still apply.
- **Approval status:** `APPROVED` (Product Owner instruction, 2026-11-26)
- **Implementation status:** `IMPLEMENTED` (documentation only, 2026-11-26) — written into `AGENTS.md`, `PROJECT_OPERATING_SYSTEM.md` (new §16, plus §2/§3/§5/§7/§8 consistency edits), `PROJECT_CURRENT_STATE.md`, `AI_SESSION_HANDOFF.md`, and `PROJECT_DOCUMENTATION_INDEX.md`, with this entry and an append-only `PROJECT_DEVELOPMENT_LOG.md` record. **Not yet committed or pushed** at the time of writing; publication requires separate owner approval. **Adoption: `PENDING`** — no task has yet been executed under this protocol, so it is not yet `VERIFIED`.

---

## Open items with no decision yet

| ID | Subject | Status |
| --- | --- | --- |
| D-013 | Early-access pilot environment & data strategy | `DISCUSSED / PROPOSED` |
| D-015 | UI/brand/design-system direction | `PROPOSED` |
| — | Create `roovia-staging` project (related to D-012/D-013) | `PROPOSED` |
| — | Enable username service gate | `PROPOSED` (blocked by D-016) |
| — | Profile `bio` as a first-class modeled field | `PROPOSED` |
| — | True activity feed vs alerts + house views | `PROPOSED` |
| — | House-deletion cascade scope | `PROPOSED` |
| — | Release signing / Play Store distribution path | `PROPOSED` |
