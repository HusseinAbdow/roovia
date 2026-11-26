# Roovia — AI Session Handoff (OpenCode ↔ ChatGPT)

**Canonical location:** `docs/project-continuity/`
**Purpose:** mandatory, verified handoff between sessions and AI providers.
**Rule:** update this file at the end of every meaningful development session. Replace the whole body with the new session — this file holds **one current handoff**, not a history (history goes in `PROJECT_DEVELOPMENT_LOG.md`).
**Integrity rule:** every fact below must be verifiable from the repository or from command output recorded in this session. Never invent tests, commits, approvals, deployment states, or completion status.

---

## A. Session metadata

| Field | Value |
| --- | --- |
| Date | **2026-11-15** |
| Branch | `feature/dashboard-copilot` |
| HEAD | `d1423d9c3b545145413bebea2499a131b6278702` (`build: isolate staging and production Firebase`, 2026-11-02) |
| vs origin | ahead by **10** commits (branch point `8aebf76`, 2026-10-16) — **not pushed** |
| Current phase | **Phase 2D.15 — AI Documentation Governance & Session Continuity Protocol** (documentation only) |
| Previous phase | Phase 2D.14 — Project Continuity & Memory System (documentation only, same day) |
| Session type | Documentation audit + governance implementation. **No source, Firebase, Android, rules, function, or data changes.** |

---

## B. Work completed

### Requested task
Establish the permanent documentation maintenance and AI handoff system: root `AGENTS.md`, documentation index, session handoff, operating-system governance rules, checklist, and ChatGPT collaboration protocol.

### Implemented changes (files created)

| File | What it is |
| --- | --- |
| `AGENTS.md` (root) | Entry-point instructions for coding agents: 7 pre-work reads, 5 in-work rules, safety restrictions, doc rules, reference table |
| `docs/project-continuity/PROJECT_DOCUMENTATION_INDEX.md` | Inventory of all 34 Markdown files with authority level, status, last-reviewed date, known inconsistencies, update triggers; 10 documented conflicts (C-1…C-10) with priorities |
| `docs/project-continuity/AI_SESSION_HANDOFF.md` | This file (sections A–H) |

### Implemented changes (files updated)

| File | Change |
| --- | --- |
| `docs/project-continuity/PROJECT_OPERATING_SYSTEM.md` | Added documentation governance: beginning/during/end-of-session protocols, the maintenance checklist, the ChatGPT collaboration protocol, and reworked §8 (file table now lists all 7 continuity files) |
| `docs/project-continuity/PROJECT_CURRENT_STATE.md` | Appended the Phase 2D.15 session record; refreshed validation results |
| `docs/project-continuity/PROJECT_DEVELOPMENT_LOG.md` | Appended the Phase 2D.15 entry (append-only) |

### Tests and actual results (run this session)

| Command | Actual result |
| --- | --- |
| `flutter analyze --no-pub` | **No issues found** (8.2s) |
| `flutter test --no-pub` | **132 passed, 1 failed** (133 total). The single failure: `test/widget_test.dart` → "Counter increments smoke test" — known stale template baseline. |
| Emulator JS rules tests | **NOT RUN** this session |
| Android builds | **NOT RUN** this session |
| Firebase/network operations | **NONE** (not permitted, not attempted) |

### Commit information
**No commits were made.** Nothing was staged, pushed, or deployed. HEAD is unchanged from the start of the session.

### Working-tree preservation (verified at end of session)
Pre-existing, untouched: `M .vscode/settings.json`, `M analysis_options.yaml`, `M android/gradle.properties`, `M docs/PROJECT_MASTER_CONTEXT.md` (2D.14 banner), untracked `docs/*.md` topic files, `docs/changelog/`, `docs/decisions/`, `test/firestore_rules/username_rules_test.js`, and `stash@{0}`.
**New this session (all untracked):** `AGENTS.md`, `docs/project-continuity/PROJECT_DOCUMENTATION_INDEX.md`, `docs/project-continuity/AI_SESSION_HANDOFF.md`, plus updates to the three continuity files listed above.

---

## C. Work not completed

| Item | Reason |
| --- | --- |
| Documentation reconciliation C-1 … C-10 (see index §9) | Deferred by design — "do not rewrite every document"; each needs a focused, approved documentation task |
| C-1 (`docs/AI_CONTEXT.md` authority conflict) | Deferred — highest-priority conflict, recommended next documentation task |
| Emulator JS rules tests (10 files) | Not run — requires `npx firebase-tools emulators:exec …`; no emulator/network use this session |
| Android staging/production builds | Not run — documentation-only session |
| Verification of deployed Firebase state | Not attempted — no network/CLI deployment checks permitted |
| Failed tests | Only the known baseline `widget_test.dart` failure (accepted, not to be "fixed" unless it becomes the approved task) |
| Blocked tasks | D-013 (pilot strategy) and D-015 (UI/brand direction) await **owner** decisions — nothing may proceed on either |

---

## D. Decisions

- **Newly approved decisions:** **none.** This session changed no decision status.
- **Proposed / discussed (unchanged, still not approved):**
  - **D-013** Early-access pilot strategy — `DISCUSSED / PROPOSED` (9 open risks recorded)
  - **D-015** UI/brand/design-system direction — `PROPOSED`
  - Create `roovia-staging` project — `PROPOSED`
  - Enable username service gate — `PROPOSED` (blocked by standing D-016: gate stays OFF)
- **Decisions awaiting owner input:** **D-013** and **D-015** (both gate the next phase).
- **Standing constraints reaffirmed, unchanged:** D-016 username gate OFF · D-017 no push/deploy/delete without approval · D-018 Android before iOS · D-019 canonical docs live in `docs/project-continuity/`.
- **No false decisions were introduced.** The pilot and UI directions remain correctly labelled as unapproved.

---

## E. Documentation maintenance

### Documents updated this session
- `AGENTS.md` (created)
- `docs/project-continuity/PROJECT_DOCUMENTATION_INDEX.md` (created)
- `docs/project-continuity/AI_SESSION_HANDOFF.md` (created)
- `docs/project-continuity/PROJECT_OPERATING_SYSTEM.md` (governance sections added)
- `docs/project-continuity/PROJECT_CURRENT_STATE.md` (session record + validation refresh)
- `docs/project-continuity/PROJECT_DEVELOPMENT_LOG.md` (append-only entry)

### Documents inspected but unchanged (and why)
- `docs/*.md` topic files (12), `docs/changelog/`, `docs/decisions/` ADRs (5), `docs/legacy-markdown/` (6), root `README.md`, root `PROJECT_CONTEXT_FOR_CHATGPT.md` — inspected for the index; **not edited** because reconciling them is separate scoped work (index §9 priority order) and editing them would exceed this session's approved scope.
- `docs/PROJECT_MASTER_CONTEXT.md` — already carries the `SUPERSEDED` banner from 2D.14; no further edit.
- `docs/project-continuity/PROJECT_MASTER_CONTEXT.md` and `PROJECT_DECISION_LOG.md` — no technical truth changed this session; nothing to update.

### Documents needing updates (carried forward)
See index §9: **C-1** `AI_CONTEXT.md` (high) · **C-2** `FIRESTORE_STRUCTURE.md` (high) · **C-3** `CLOUD_FUNCTIONS.md` (high) · **C-4** `ANALYTICS.md` + `ROADMAP.md` (medium) · **C-5** `ROADMAP.md` pilot/UI lines (blocked on owner) · **C-8…C-10** (low).

### Reasons for omissions
Scope was "documentation audit + governance implementation". Reconciling stale topic docs was explicitly out of scope for this session; flagging them in the index satisfies the flag-don't-silently-fix rule.

---

## F. Project state

- **Current milestones:** security-hardening arc (Phase 2D) complete in source and committed locally; continuity + governance documentation set complete; product/UX phase **not started** (blocked on D-013/D-015).
- **Security status (unchanged, verified 2026-11-15):** `users/{uid}` owner-only (no list, no delete) · `user_profiles`/`house_public`/`usernames` client read-only · deterministic notification create envelope · participant financial fields restricted · **username gate OFF** · no client account-deletion path · `house_images` storage rules permissive (known) · no secrets in docs (grepped).
- **Deployment status:** repository rules/functions may be **ahead of production** — deployment state **UNKNOWN**, not checked. Source headers mark `claimUsername`, `changeUsername`, `joinByInvite`, `syncHousePublic`, `syncUserPublicProfile` as **"NOT deployed"**. `roovia-staging` project does not exist. **Nothing was deployed this session.**
- **Known risks:** no backups, no consent/privacy artifact, no self-service account deletion, release builds debug-signed (no store path), stale topic docs (C-1…C-5), emulator test freshness unverified, `stash@{0}` holds unmerged dashboard WIP.

---

## G. Next task

- **Recommended next phase:** **Phase 2D.16 — Documentation reconciliation (high-priority conflicts)**, documentation only.
- **Exact next implementation task:** reconcile **C-1** (`docs/AI_CONTEXT.md` governance conflict) and **C-2** (`docs/FIRESTORE_STRUCTURE.md` access-model errors), then **C-3** (`docs/CLOUD_FUNCTIONS.md` 3-of-8 functions). Source-verified edits only; update the index statuses afterwards.
- **Required prerequisites:**
  1. Owner approval for the documentation-reconciliation scope (documentation-only, no code).
  2. Owner decisions on **D-013** (pilot strategy) and **D-015** (UI/brand direction) before any product/UI work begins.
  3. Read `AGENTS.md` → `PROJECT_OPERATING_SYSTEM.md` → this file → `PROJECT_DOCUMENTATION_INDEX.md` §9.

---

## H. ChatGPT briefing

**Where Roovia stands.** Branch `feature/dashboard-copilot` @ `d1423d9`, 10 commits ahead of origin, nothing pushed or deployed. The October–November security arc is done in source: public projections (`user_profiles`, `house_public`), trusted Callables (usernames, invites), owner-only private `users/{uid}` rules, and Android staging/production environment isolation. Validation today: `flutter analyze` clean, `flutter test` 132 passed / 1 failed (the known stale `widget_test.dart` baseline). Firebase deployment state is unverified; newer functions say "NOT deployed" in their headers. The username migration gate is OFF and must stay off.

**What changed in this session (Phase 2D.15).** Documentation governance only: root `AGENTS.md` created; `PROJECT_DOCUMENTATION_INDEX.md` created (34 Markdown files inventoried, 10 conflicts C-1…C-10 recorded); `AI_SESSION_HANDOFF.md` created; `PROJECT_OPERATING_SYSTEM.md` extended with beginning/during/end-of-session documentation protocols, the maintenance checklist, and the ChatGPT collaboration protocol. No code, rules, functions, Android config, or data were touched; no commits.

**What ChatGPT needs to review.** (1) The new `AGENTS.md` and OS governance sections for policy fit. (2) The index's conflict list and priority order — especially **C-1**: `docs/AI_CONTEXT.md` still claims to be "the operating guide" and forbids routine handover logs, directly contradicting the new mandatory handoff protocol. (3) Confirm the authority hierarchy (source/rules > canonical continuity docs > topic docs > historical) matches your intent.

**What decisions need the owner's input.** **D-013** early-access pilot (does `roovia-app` become pilot+production, or is `roovia-staging` still created — with backups, consent, deletion, and release-process questions listed in the Decision Log) and **D-015** UI/brand direction (the "modern premium friendly-social" recommendation is *not* approved). Also pending: whether to create the staging project, and when (if ever) to enable the username gate. None of these may be treated as approved.

**What should happen next.** Preferred: owner approves a documentation-only reconciliation pass (C-1 → C-2 → C-3) so the topic docs stop contradicting the rules. After the two owner decisions land, start the **UI/UX audit** (D-015 work order item 1) as the first product task. Continue to forbid push/deploy/delete/branch surgery without explicit approval.
