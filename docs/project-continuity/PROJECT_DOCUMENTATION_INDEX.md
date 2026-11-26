# Roovia — Project Documentation Index

**Canonical location:** `docs/project-continuity/`
**Purpose:** single inventory of **all** Markdown documentation in the repository, with authority levels and staleness status.
**Last reviewed:** **2026-11-15** (full repository Markdown sweep; 31 files at sweep time, 34 after this governance set was added).
**Reviewed by:** OpenCode session, Phase 2D.15.
**Targeted update:** **2026-11-26** — `AGENTS.md` and `PROJECT_OPERATING_SYSTEM.md` rows refreshed for decision **D-020** (Product Owner task authorization); `PROJECT_DECISION_LOG.md` now holds D-001…D-020; the `Reviewed` column of the five continuity rows edited that day was advanced to 2026-11-26. No files added or removed, so no new links; no full sweep was performed.

> **Authority rule:** source code and security rules are always authoritative over documentation.
> When two documents disagree, the one with the higher authority level below wins — and the loser must be corrected or flagged here.

---

## 1. Status vocabulary

| Status | Meaning |
| --- | --- |
| `CURRENT` | Reviewed 2026-11-15 and consistent with source (at its scope) |
| `NEEDS_REVIEW` | Broadly useful but not fully re-verified, or partially stale |
| `OUTDATED` | Contains statements known to be false against current source |
| `HISTORICAL` | Retained for history; not a source of current truth |
| `SUPERSEDED` | Explicitly replaced by a canonical document (banner present) |

## 2. Authority levels

| Level | Meaning |
| --- | --- |
| `ENTRY` | First file an agent must read |
| `CANONICAL` | Governing continuity document; wins over all lower levels |
| `TOPIC` | Detailed reference for one subject; loses to `CANONICAL` and to source |
| `DECISION-DETAIL` | Long-form rationale behind a decision; decision *status* lives in the Decision Log |
| `SESSION-RECORD` | Point-in-time record; never rewritten |
| `HISTORICAL` | Kept only so history is not lost |

---

## 3. Root Markdown (3 files)

| Path | Purpose | Authority | Components | Status | Reviewed | Known inconsistencies | Update triggers |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `AGENTS.md` | Permanent entry-point instructions for coding agents (pre-work reads, in-work rules, **mandatory Product Owner task authorization**, safety restrictions) | `ENTRY` | all | `CURRENT` | 2026-11-26 | none | any change to workflow, approvals, task authorization, safety rules, or the continuity file set |
| `README.md` | Stock Flutter starter text | `HISTORICAL` | none | `OUTDATED` | 2026-11-15 | does not describe the product at all | when a public/introduction readme is explicitly requested |
| `PROJECT_CONTEXT_FOR_CHATGPT.md` | Post-mortem of the 2026-09-26 payment-rejection dialog crash and its fix | `SESSION-RECORD` | `expense_detail_screen.dart` | `HISTORICAL` | 2026-11-15 | none — content is a dated incident record | never (append a new incident record instead) |

## 4. `docs/` topic documents (12 files)

| Path | Purpose | Authority | Components | Status | Reviewed | Known inconsistencies | Update triggers |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `docs/AI_CONTEXT.md` | Older AI working guide (architecture philosophy, coding conventions, doc rules) | `TOPIC` *(governance role disputed)* | all | `NEEDS_REVIEW` | 2026-11-15 | **Authority conflict:** opens with "the operating guide for future AI assistants" — that role now belongs to `AGENTS.md` + `PROJECT_OPERATING_SYSTEM.md`. **Policy conflict:** says "development logs are only created when explicitly requested" and "do not create handover logs after every prompt", which contradicts the now-mandatory end-of-session handoff/log protocol. | reconcile with `AGENTS.md`/`PROJECT_OPERATING_SYSTEM.md` (recommended: demote to topic doc and remove the governance claims) |
| `docs/ANALYTICS.md` | Analytics Phase 1 description | `TOPIC` | `analytics_service.dart`, analytics screens | `OUTDATED` | 2026-11-15 | states "no analytics dashboard UI has been built yet" — false since commit `0dfa197` (2026-09-19) | analytics architecture or UI changes |
| `docs/ARCHITECTURE.md` | Layering, bootstrap, navigation, folder roles | `TOPIC` | `lib/` structure | `NEEDS_REVIEW` | 2026-11-15 | predates `user_profiles`/`house_public` projections and the analytics screen suite; not re-verified line-by-line this session | layering, navigation, or folder-responsibility changes |
| `docs/CLOUD_FUNCTIONS.md` | Function descriptions | `TOPIC` | `functions/` | `OUTDATED` | 2026-11-15 | documents only 3 functions; source exports **8** (missing `claimUsername`, `changeUsername`, `joinByInvite`, `syncHousePublic`, `syncUserPublicProfile`) | any `functions/**` change or deployment |
| `docs/FIRESTORE_STRUCTURE.md` | Collection/field reference | `TOPIC` | `firestore.rules`, all models/services | `OUTDATED` | 2026-11-15 | (a) says `users/{uid}` is "read by signed-in users" — false since `4da1089` (owner-only `get`, `list: false`); (b) no mention of `user_profiles`, `house_public`, `usernames/`, `config/usernameService` | any schema, rules, or projection change |
| `docs/NOTIFICATION_SYSTEM.md` | Two-layer notification model | `TOPIC` | `fcm_service.dart`, notification rules/functions | `NEEDS_REVIEW` | 2026-11-15 | does not mention server-only notification types or the strict client-create envelope in current rules | notification rules or relay changes |
| `docs/PAYMENT_SYSTEM.md` | Billing/proof flow summary | `TOPIC` | `expense_service.dart`, `storage.rules` | `NEEDS_REVIEW` | 2026-11-15 | not re-verified line-by-line this session; ADR-003 covers the same ground | billing state-machine or proof changes |
| `docs/PROJECT_MASTER_CONTEXT.md` | Old master context (2026-07-01) | `HISTORICAL` | architecture, rules, services | `SUPERSEDED` | 2026-11-15 | superseded banner added 2026-11-15; body still contains false access statements (retained intentionally as history) | never (canonical copy lives in `project-continuity/`) |
| `docs/PROJECT_VISION.md` | Short product vision | `TOPIC` | product direction | `CURRENT` | 2026-11-15 | none known; consistent with canonical master context | vision/scope change approved by owner |
| `docs/ROADMAP.md` | Future priorities | `TOPIC` | planning | `OUTDATED` | 2026-11-15 | (a) "dashboard UI not started yet" — false since `0dfa197`; (b) does not reflect the proposed pilot/UI-first direction (D-013/D-015, both unapproved) | any approved priority change |
| `docs/SERVICES.md` | Service-layer reference | `TOPIC` | `lib/services/` | `NEEDS_REVIEW` | 2026-11-15 | missing `username_service.dart` and `invite_parsing.dart`; otherwise consistent | service added/removed/renamed |
| `docs/UI_GUIDELINES.md` | Current visual language | `TOPIC` | `lib/screens/`, theme in `main.dart` | `NEEDS_REVIEW` | 2026-11-15 | direction is explicitly provisional pending D-015 (UI/brand is `PROPOSED`, not approved) | approval of D-015 or theme changes |

## 5. `docs/changelog/` (1 file)

| Path | Purpose | Authority | Components | Status | Reviewed | Known inconsistencies | Update triggers |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `docs/changelog/2026-07-17-session-01.md` | Analytics Phase 1 session record | `SESSION-RECORD` | analytics | `HISTORICAL` | 2026-11-15 | lists `lib/models/analytics_models.dart`, which does not exist today (model is `lib/models/financial_analytics.dart`) | never (append-only history) |

## 6. `docs/decisions/` (5 files)

| Path | Purpose | Authority | Components | Status | Reviewed | Known inconsistencies | Update triggers |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `docs/decisions/ADR-001-Billing-Architecture.md` | Firestore billing rationale | `DECISION-DETAIL` | expenses, rules | `CURRENT` | 2026-11-15 | status "Accepted" == `APPROVED` in Decision Log D-001 | architecture change superseding it |
| `docs/decisions/ADR-002-Notification-System.md` | Canonical notifications rationale | `DECISION-DETAIL` | notifications, functions | `CURRENT` | 2026-11-15 | maps to D-002 | as above |
| `docs/decisions/ADR-003-Payment-Proofs.md` | PDF-only proofs rationale | `DECISION-DETAIL` | proofs, storage | `CURRENT` | 2026-11-15 | maps to D-003 | as above |
| `docs/decisions/ADR-004-Reminder-Automation.md` | Scheduled reminders rationale | `DECISION-DETAIL` | `processBillReminders` | `CURRENT` | 2026-11-15 | maps to D-004 | as above |
| `docs/decisions/ADR-005-Firebase-Storage.md` | Storage namespaces rationale | `DECISION-DETAIL` | `storage.rules` | `CURRENT` | 2026-11-15 | maps to D-005 | as above |

> Decision **statuses** are governed by `PROJECT_DECISION_LOG.md` (canonical). ADRs never change status on their own.

## 7. `docs/legacy-markdown/` (6 files, gitignored)

| Path | Purpose | Authority | Components | Status | Reviewed | Known inconsistencies | Update triggers |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `docs/legacy-markdown/DEV_ASSISTANT_QA.md` | Old assistant behaviour rules + 2026-05-02 status | `HISTORICAL` | — | `HISTORICAL` | 2026-11-15 | superseded as guidance by `AGENTS.md`/OS; status section is a year stale | never |
| `docs/legacy-markdown/FUTURE_FEATURES_AND_ROADMAP.md` | Old financial-model roadmap (Phase 1 estimates) | `HISTORICAL` | — | `HISTORICAL` | 2026-11-15 | superseded by `docs/ROADMAP.md` and the canonical roadmap section | never |
| `docs/legacy-markdown/ios-launchimage-README.md` | Flutter iOS launch-screen template note | `HISTORICAL` | `ios/` | `HISTORICAL` | 2026-11-15 | iOS is out of scope | never |
| `docs/legacy-markdown/NOTIFICATION_VERIFICATION_CHECKLIST.md` | Manual push/reminder verification checklist | `HISTORICAL` | notifications | `HISTORICAL` | 2026-11-15 | predates the deterministic-ID rules envelope | never |
| `docs/legacy-markdown/PROJECT_CONTEXT_FOR_CHATGPT.md` | Pointer file to the old master context | `HISTORICAL` | — | `HISTORICAL` | 2026-11-15 | links to `docs/PROJECT_MASTER_CONTEXT.md`, which is now `SUPERSEDED` — link target should point at the canonical copy if the file is ever revived | never (canonical entry is `AGENTS.md`) |
| `docs/legacy-markdown/TECH_STACK.md` | Long-form technology stack write-up (2026 era) | `HISTORICAL` | stack | `HISTORICAL` | 2026-11-15 | predates `cloud_functions` Callables, projections, environment isolation | never |

## 8. `docs/project-continuity/` (7 files — the canonical set)

| Path | Purpose | Authority | Components | Status | Reviewed | Known inconsistencies | Update triggers |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `docs/project-continuity/PROJECT_OPERATING_SYSTEM.md` | How work is done: workflow, approvals, testing, Git safety, **documentation governance**, and the **Product Owner task lifecycle (§16, D-020)** | `CANONICAL` | process | `CURRENT` | 2026-11-26 | §13–§15 governance added 2026-11-15; §16 task authorization added 2026-11-26 | workflow/policy change |
| `docs/project-continuity/PROJECT_MASTER_CONTEXT.md` | What Roovia is: identity, stack, architecture, data model, functions, constraints | `CANONICAL` | architecture | `CURRENT` | 2026-11-15 | none known (written from source this cycle) | architecture, schema, stack, or function changes |
| `docs/project-continuity/PROJECT_CURRENT_STATE.md` | Where the project is now: branch, phase, status, next task | `CANONICAL` | planning | `CURRENT` | 2026-11-26 | §1 Git facts + §1.1 collaboration status refreshed for publication/D-020; older sections retained as history | **end of every session** |
| `docs/project-continuity/PROJECT_DECISION_LOG.md` | Decisions D-001…D-020 with statuses | `CANONICAL` | planning | `CURRENT` | 2026-11-26 | pilot (D-013) and UI direction (D-015) correctly remain unapproved | any decision status change |
| `docs/project-continuity/PROJECT_DEVELOPMENT_LOG.md` | Append-only chronology of significant work | `CANONICAL` | history | `CURRENT` | 2026-11-26 | append-only — never rewrite | **end of every meaningful session** |
| `docs/project-continuity/PROJECT_DOCUMENTATION_INDEX.md` (this file) | Inventory + authority + staleness of all Markdown | `CANONICAL` | documentation | `CURRENT` | 2026-11-26 | — | any document added, removed, or re-statused |
| `docs/project-continuity/AI_SESSION_HANDOFF.md` | Mandatory OpenCode ↔ ChatGPT handoff (sections A–H) | `CANONICAL` | session sync | `CURRENT` | 2026-11-26 | rewritten for 2026-11-26 (D-020); the 2026-11-15 handoff is preserved in the development log | **end of every meaningful session** |

---

## 9. Conflicts discovered and recommended reconciliation

| # | Conflict | Recommendation | Priority |
| --- | --- | --- | --- |
| C-1 | `docs/AI_CONTEXT.md` claims the "operating guide" role and forbids routine handover logs — contradicts `AGENTS.md` + the mandatory handoff protocol | Demote `AI_CONTEXT.md` to topic doc; remove/replace its governance claims; keep its architecture philosophy sections | **High** |
| C-2 | `docs/FIRESTORE_STRUCTURE.md` documents `users/{uid}` as readable by any signed-in user; rules since `4da1089` deny it | Rewrite the access column from `firestore.rules`; add `user_profiles`, `house_public`, `usernames`, `config/usernameService` | **High** |
| C-3 | `docs/CLOUD_FUNCTIONS.md` lists 3 of 8 exported functions | Add the 5 newer exports with their deployment caveat ("NOT deployed" per source headers) | **High** |
| C-4 | `docs/ANALYTICS.md` + `docs/ROADMAP.md` say the analytics dashboard UI does not exist | Correct both against commit `0dfa197` and the current screens | **Medium** |
| C-5 | `docs/ROADMAP.md` does not reflect the proposed pilot/UI-first direction | Update **only after** D-013/D-015 are approved by the owner — do not pre-write proposals as plans | **Medium** (blocked on owner) |
| C-6 | `docs/PROJECT_MASTER_CONTEXT.md` body contradicts current rules | No action — banner already marks it `SUPERSEDED`; keep as history | Closed |
| C-7 | `docs/legacy-markdown/PROJECT_CONTEXT_FOR_CHATGPT.md` links to the superseded master context | No action (file is historical and gitignored) | Closed |
| C-8 | `docs/SERVICES.md` omits `username_service.dart`, `invite_parsing.dart` | Add both when services are next touched | Low |
| C-9 | `docs/ARCHITECTURE.md` / `docs/NOTIFICATION_SYSTEM.md` / `docs/PAYMENT_SYSTEM.md` not re-verified line-by-line | Schedule a focused reconciliation pass against source | Low |
| C-10 | `README.md` is stock Flutter text | Rewrite only if the owner wants a public readme | Low |

**Do not rewrite every document.** Reconcile in priority order, one focused documentation task at a time, and record each reconciliation in `PROJECT_DEVELOPMENT_LOG.md`.

---

## 10. Non-Markdown technical sources (not part of this inventory, but authoritative)

`firestore.rules`, `storage.rules`, `functions/**`, `lib/**`, `android/**`, `test/**`, `pubspec.yaml`, `firebase.json`, `.firebaserc` — **these win over any Markdown file.**
