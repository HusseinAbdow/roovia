# Roovia — Project Development Log

**Canonical location:** `docs/project-continuity/`
**Type:** append-only chronological record of significant work.
**Rule:** never rewrite past entries. Add new sessions at the bottom. Never invent dates, hashes, counts, or test results — only record what is evidenced (Git history, tests run, or explicitly labeled reports).

**Entries below marked `[GIT]` are derived directly from repository history and were verified on 2026-11-15.**
**Entries marked `[DOC]` come from existing project documents.**
**Entries marked `[SESSION]` are session records.**

---

## 2026-03-06 → 2026-03-08 — Foundation `[GIT]`
- `161304d` 2026-03-06 `first roovia commit`
- `9e8e49c` 2026-03-08 sign-up / sign-in pages, Firebase Auth wired, `HouseService` created
- `e20e244` 2026-03-08 bottom-nav `MainScreen`, profile/feed screens after login
- `c52750e` 2026-03-08 removed ChatGPT project context from the repo

**Discovery:** early decision to keep AI chat context out of the repository — later reversed by explicit documentation policy (see D-019).

## 2026-03-20 → 2026-04-13 — House lifecycle and chat `[GIT]`
- `1c2fe73` 2026-03-20 house lifecycle, join-request workflow, resilient Firebase handling
- `565dade` 2026-03-21 capacity enforcement at request time; Bartın Merkez mahalle-based create/search UX
- `498375d` 2026-04-10 fix: house chat permission-denied (rules matched on the wrong membership field)
- `1f2c8e5`, `3ec304e` 2026-04-13 chat profile edit and UI improvements

## 2026-05-02 → 2026-05-25 — Dashboard, expenses, push, uploads `[GIT]`
- `8af6f3f` 2026-05-02 dashboard/chat unread system, profile editing, Firebase rule updates
- `fd0c634` 2026-05-03 **security hygiene:** ignore sensitive files, stop tracking `google-services.json`
- `bb53b4a` 2026-05-03 expenses: notifications, paid-tracking UI, Firestore rules, context update
- `d05af53` 2026-05-07 bill paid-check, UI improvements, in-app notifications
- `db75ed1` 2026-05-17 production-ready bill tracking and notification system
- `0da490c` 2026-05-17 remove Android build reports, ignore build outputs
- `52bd06c` 2026-05-21 push notification attempts — **known issues, considered fixable**
- `4a5cabf` 2026-05-23 push notifications working
- `5c12d93` 2026-05-25 profile picture upload and PDF payment-proof upload working

## 2026-07-01 → 2026-07-17 — Analytics Phase 1 and documentation baseline `[GIT] [DOC]`
- `d4020ad` 2026-07-01 `analytics phase 1` — **the only commit that ever touched `docs/PROJECT_MASTER_CONTEXT.md`** (1220 lines; content header "Last updated: 2026-07-01").
- `[DOC]` 2026-07-17 session record `docs/changelog/2026-07-17-session-01.md`: added `AnalyticsService` as a single read-only analytics entry point, analytics models, and the topic docs `ANALYTICS.md`, `ARCHITECTURE.md`, `SERVICES.md`, `AI_CONTEXT.md`, `ROADMAP.md`, plus ADR-001…005.
  - **Recorded discrepancy:** that changelog lists `lib/models/analytics_models.dart`, which does not exist in the current tree (analytics model today is `lib/models/financial_analytics.dart`). Treat the file list as historical.
  - **Recorded discrepancy:** the changelog/commit date is 2026-07-01/2026-07-17, while several topic docs carry `Last updated` only implicitly by file date. These docs are the **documentation baseline** and are now stale in places (see 2026-11-15 audit).

## 2026-09-19 → 2026-09-30 — Analytics dashboard UI and UX polish `[GIT]`
- `0dfa197` 2026-09-19 `feat(analytics): add financial analytics dashboard` — **contradicts `docs/ANALYTICS.md` and `docs/ROADMAP.md`, which still say "no analytics dashboard UI has been built yet" / "dashboard UI not started yet". Those docs are stale; the code is authoritative.**
- `c3f1e8e` 2026-09-25 secure member financial data and payment flows
- `8b2117f` 2026-09-27 fix: payment proof dialog lifecycle crash
  - `[DOC]` Root `PROJECT_CONTEXT_FOR_CHATGPT.md` post-mortem: `_promptRejectionReason()` disposed a `TextEditingController` while the dialog route was still animating out → `TextEditingController used after being disposed` at `expense_detail_screen.dart:87`, with secondary cascade assertions. Fix: `_RejectionReasonDialog` StatefulWidget owning the controller; `mounted` checks before `ScaffoldMessenger`. **Verified on a real device per that record.**
- `79f8d42`, `e8241ca`, `d8d325c` 2026-09-27 money formatting/totals, expense loading/empty states, search loading/error/empty states
- `013ebb4`, `4461061`, `f1c7297`, `7d7516d`, `e9263e4`, `6fd3668` 2026-09-30 alerts loading states, dashboard Bills card routing, bill status terminology, owner wording, user-facing error messages, loading-state polish

## 2026-10-04 → 2026-10-12 — Participant data isolation and rules security `[GIT]`
- `5562ccc` 2026-10-04 complete owner wording cleanup
- `d46355b` 2026-10-04 isolate member expense participant data
- `09e69cd` 2026-10-09 handle expense stream errors and retries
- `e4dbeda` 2026-10-12 persist authentication and guard notification routing
- `369aca5` 2026-10-12 protect participant financial fields in Firestore rules
- `afc402a` 2026-10-12 secure notification creation and document IDs (deterministic-ID producer envelope)
- `fa39a69` 2026-10-12 public profile and house discovery rules foundation

## 2026-10-13 → 2026-10-16 — Trusted backend foundation `[GIT]`
- `a642e2d` 2026-10-13 transactional username service with fail-closed migration gate
- `28e903b` 2026-10-13 emulator-only username audit with anonymized triage
- `7a4147e` 2026-10-13 **fail closed on truncated legacy username scans** (scan limit → reject rather than guess)
- `cf302d3` 2026-10-15 `house_public` projected from current house state transactionally
- `ac5576b` 2026-10-15 secure invitation joining through Firebase Callables (`joinByInvite`)
- `fc264d9` 2026-10-16 emulator-only public profile backfill foundation
- `c096030` 2026-10-16 rules allow the unclaimed-username sentinel (`''`) in public profiles
- `8aebf76` 2026-10-16 backfill supports unclaimed usernames — **this is the merge-base with `origin/feature/dashboard-copilot`**

## 2026-10-20 → 2026-11-02 — Public profiles, private hardening, environment isolation `[GIT]`
- `0262999` 2026-10-20 integrate trusted username Callables into profile editing
- `f42ae89` 2026-10-20 register with the unclaimed username sentinel
- `8b9e5ca` 2026-10-21 trusted public profile sync projection (`syncUserPublicProfile`)
- `37f7344` 2026-10-21 **security:** make `user_profiles` client-read-only
- `df4a4b0`, `660b14d`, `6e4a90d`, `ea2c936` 2026-10-30 cross-user reads migrated to `user_profiles`: member names → expense payers → user screens → **expense notification names** (`ea2c936`)
- `4da1089` 2026-11-02 **security:** restrict private user document access (`users/{uid}` owner-only get, no list, no delete)
- `d1423d9` 2026-11-02 **build:** isolate staging and production Firebase (flavors + `FIREBASE_ENV` + Gradle mismatch guard) — **current HEAD**

**State at end of this arc:** 10 commits ahead of `origin/feature/dashboard-copilot`; username gate still OFF; newer Callables/projections marked "NOT deployed" in source headers.

---

## 2026-11-15 — Phase 2D.14 Project Continuity & Memory System `[SESSION]`

**Mode:** full project audit + documentation preparation. **Documentation only.** No source, build, rules, function, or data changes.

### Inspection performed
- Git: `status`, `log` (56 commits, full chronological dump), `branch -vv`, `stash list`, `diff`, `ls-files`, ignored-file survey.
- Docs: entire `docs/` tree (tracked + untracked + gitignored legacy), root `PROJECT_CONTEXT_FOR_CHATGPT.md`, `README.md`.
- Source: `lib/main.dart`, `lib/firebase_environment.dart`, `lib/firebase_options*.dart`, services/models/screens inventory.
- Backend: `functions/index.js` (8 exports), `housePublic.js`, `invites.js`, `publicProfile.js`, `usernames.js`.
- Rules: `firestore.rules` (447 lines) and `storage.rules` (65 lines) read in full.
- Android: `android/app/build.gradle.kts`, `gradle.properties`, `AndroidManifest.xml`, flavor/source-set layout.
- Firebase config: `firebase.json`, `.firebaserc`, `google-services.json` presence (production only, gitignored).

### Validation actually run
| Command | Result |
| --- | --- |
| `flutter analyze --no-pub` | **No issues found** (17.3s) |
| `flutter test --no-pub` | **132 passed, 1 failed / 133 total** — failure is `test/widget_test.dart` "Counter increments smoke test" (known stale template baseline) |

Not run: emulator-based JS rules tests; Android builds; any Firebase/network operation.

### Created
- `docs/project-continuity/PROJECT_OPERATING_SYSTEM.md`
- `docs/project-continuity/PROJECT_MASTER_CONTEXT.md`
- `docs/project-continuity/PROJECT_CURRENT_STATE.md`
- `docs/project-continuity/PROJECT_DECISION_LOG.md`
- `docs/project-continuity/PROJECT_DEVELOPMENT_LOG.md` (this file)

### Preserved
- All three modified tracked files (`.vscode/settings.json`, `analysis_options.yaml`, `android/gradle.properties`) untouched.
- All untracked docs and `test/firestore_rules/username_rules_test.js` untouched.
- `stash@{0}` untouched.
- No files deleted, staged, committed, pushed, deployed, or reset.

### Discoveries recorded during this audit
1. **Documentation baseline drift:** `docs/ANALYTICS.md` and `docs/ROADMAP.md` (2026-07-17) still state the analytics dashboard UI does not exist, but `0dfa197` (2026-09-19) added it.
2. **Security drift:** root `docs/PROJECT_MASTER_CONTEXT.md` and `docs/FIRESTORE_STRUCTURE.md` still state any signed-in user may read `users/{uid}` — false since `4da1089`.
3. **Missing coverage:** no existing doc mentions `user_profiles`, `house_public`, `usernames/`, or `config/usernameService`.
4. **Stale comment:** `functions/publicProfile.js` header says clients can still write `user_profiles`; `firestore.rules` now denies it (rules authoritative).
5. **Baseline test count grew** from the previously reported "46 passed + 1 failure" to **132 passed + 1 failure** — the suite has expanded; the same single legacy failure remains.
6. **No backup/consent/deletion/release path exists** — recorded as open risks for the proposed pilot (D-013).

---

## 2026-11-15 — Phase 2D.15 AI Documentation Governance & Session Continuity Protocol `[SESSION]`

**Mode:** documentation audit + implementation. **Documentation only.** No source, build, rules, function, or data changes.

### Inspection performed
- Confirmed **no root `AGENTS.md`/`CLAUDE.md` existed** before this session.
- Full Markdown sweep of the repository (excluding build artifacts/`node_modules`): **31 files at sweep time**, each classified as TRACKED (3: `README.md`, `PROJECT_CONTEXT_FOR_CHATGPT.md`, `docs/PROJECT_MASTER_CONTEXT.md`), UNTRACKED (22), or gitignored (6 in `docs/legacy-markdown/`).
- Re-read `docs/project-continuity/` (5 files from Phase 2D.14) and the root/topic/ADR/changelog/legacy documents for the index.
- Re-verified Git state: `feature/dashboard-copilot` @ `d1423d9c3b545145413bebea2499a131b6278702`, ahead 10, working tree unchanged from 2D.14, `stash@{0}` intact.

### Validation actually run
| Command | Result |
| --- | --- |
| `flutter analyze --no-pub` | **No issues found** (8.2s) |
| `flutter test --no-pub` | **132 passed, 1 failed / 133 total** — failure is the known `test/widget_test.dart` counter baseline |

Not run: emulator JS rules tests; Android builds; any Firebase/network operation.

### Created
- `AGENTS.md` (root) — entry-point agent instructions: 7 pre-work reads, 5 in-work rules, safety restrictions, documentation rules, reference table.
- `docs/project-continuity/PROJECT_DOCUMENTATION_INDEX.md` — inventory of all **34** Markdown files (31 existing + `AGENTS.md` + index + handoff) with purpose, authority level, components, status (`CURRENT`/`NEEDS_REVIEW`/`OUTDATED`/`HISTORICAL`/`SUPERSEDED`), last-reviewed date, known inconsistencies, and update triggers; plus 10 documented conflicts (C-1…C-10) with reconciliation priorities.
- `docs/project-continuity/AI_SESSION_HANDOFF.md` — mandatory OpenCode ↔ ChatGPT handoff with sections A–H (metadata, completed work, incomplete work, decisions, documentation maintenance, project state, next task, ChatGPT briefing).

### Updated
- `docs/project-continuity/PROJECT_OPERATING_SYSTEM.md` — §4 inspection list now starts from `AGENTS.md` + handoff + index; §8 file table expanded from 5 to **7** continuity files with update cadence; §12 handoff list now requires index + `AI_SESSION_HANDOFF.md`; **new §13 Documentation governance** (beginning/during/end-of-session protocols), **§14 Documentation maintenance checklist** (7 items marked DONE / NOT REQUIRED / BLOCKED), **§15 ChatGPT collaboration protocol** (ChatGPT has no repository access; must request the handoff; OpenCode must supply context; challenge inconsistencies; no implementation from unsupported historical assumptions).
- `docs/project-continuity/PROJECT_CURRENT_STATE.md` — Phase 2D.15 session record + refreshed validation + untracked-file list.
- `docs/project-continuity/PROJECT_DEVELOPMENT_LOG.md` — this append-only entry.

### Defect found and corrected
- **Decision-ID cross-reference errors** in `PROJECT_CURRENT_STATE.md` introduced during Phase 2D.14: pilot/UI decisions were cited as `D-010`/`D-011` and staging as `D-009`. Correct IDs are **D-013** (pilot), **D-015** (UI/brand), **D-012** (staging environment). Corrected in place; `PROJECT_DECISION_LOG.md` was already correct. No decision status changed.

### Discoveries recorded
1. `docs/AI_CONTEXT.md` still claims to be "the operating guide for future AI assistants" and forbids routine handover logs — **directly conflicts** with `AGENTS.md` and the new mandatory handoff protocol (conflict **C-1**, highest priority).
2. `docs/FIRESTORE_STRUCTURE.md` still documents `users/{uid}` as readable by any signed-in user (false since `4da1089`) — conflict **C-2**.
3. `docs/CLOUD_FUNCTIONS.md` documents 3 of 8 exported functions — conflict **C-3**.
4. `docs/ANALYTICS.md` and `docs/ROADMAP.md` still claim the analytics dashboard UI does not exist (false since `0dfa197`) — conflict **C-4**.
5. Markdown inventory: 31 files before this session; only 3 tracked in Git — **28 of 31 documents are uncommitted or gitignored**, i.e. one `git clean` away from being lost. Recorded as a continuity risk (committing them requires explicit owner approval).

### Preserved
- All pre-existing modified tracked files, all untracked files, and `stash@{0}` untouched. No files deleted. Nothing staged, committed, pushed, deployed, or reset.

---

## 2026-11-26 — Integration branch published; Product Owner task authorization protocol (D-020) `[SESSION]`

**Mode:** owner-approved publication followed by documentation-only governance work. No application source, rules, functions, Firebase configuration, credentials, or data changes.

### Publication (owner-approved)
- Commit `b15f9a0` `docs: publish agent entry point, continuity set, ADRs and topic docs` — 26 files (25 new + 1 modified), 2 286 insertions: root `AGENTS.md`, the seven `docs/project-continuity/` files, ADR-001…005, `docs/changelog/2026-07-17-session-01.md`, the 11 `docs/` topic documents, and the `SUPERSEDED` banner in `docs/PROJECT_MASTER_CONTEXT.md`. Excluded and left local: `.vscode/settings.json`, `analysis_options.yaml`, `android/gradle.properties`, `test/firestore_rules/username_rules_test.js`.
- `git push origin feature/dashboard-copilot` → `8aebf76..b15f9a0` (fast-forward, no force). Remote HEAD verified with `git ls-remote`: `b15f9a04671a04710458e77ea837fb4e61379296`. Pre-push scans found no credentials or prohibited files (placeholder strings occur only in tests; `lib/firebase_options_staging.dart` is a `null` stub).
- Not pushed: `main`, `development`, `feature/analytics-dashboard`, `backup-before-roovia-reset`, tags (remote has 0). `stash@{0}` untouched.

### Documentation (this session)
- Recorded **D-020** Product Owner task authorization protocol (`APPROVED` 2026-11-26): `ASSIGN → PLAN → IMPLEMENT → TEST → SUBMIT PR → STOP → OWNER REVIEW → OWNER INTEGRATES → OWNER AUTHORIZES NEXT TASK`, one active task at a time, exact stop line `TASK COMPLETED — AWAITING PRODUCT OWNER REVIEW`, planning ≠ authorization, handling of change requests and unexpected discoveries.
- Updated: `AGENTS.md` (mandatory authorization section), `PROJECT_OPERATING_SYSTEM.md` (new §16 + §2/§3/§5/§7/§8 consistency), `PROJECT_DECISION_LOG.md` (D-020), `PROJECT_CURRENT_STATE.md` (published branch/commit, §1.1 collaboration status, validation refresh), `AI_SESSION_HANDOFF.md` (rewritten for this session), `PROJECT_DOCUMENTATION_INDEX.md` (responsibility rows, D-range corrected to D-001…D-020, `Reviewed` dates), and this entry.
- Nothing from this documentation turn was staged, committed, or pushed — Git restrictions for the turn.

### Discoveries recorded
1. Remote `main` is at `a6d1d15`, ahead of the cached `origin/main` (`d4020ad`); those commits have never been fetched locally. Flagged for the owner — inspect before any `main` work.
2. `test/firestore_rules/username_rules_test.js` (untracked) fails against current `firestore.rules` because it encodes a rejected rules-only design superseded by `37f7344`/D-010; it must not be published as-is.
3. `username_audit_test.js` cannot run because `firebase.json` has no `emulators.auth` block — `--only firestore,auth` starts Firestore only, so Auth calls fall through to production credentials. Adding that block is a repository change needing approval.
4. Emulator tests require JDK ≥ 21 (`firebase-tools` 15.30.2) and `NODE_PATH=<repo>/functions/node_modules`; the run command printed in the test headers does not resolve modules on a clean clone.
