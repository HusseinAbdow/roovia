# Roovia — Project Current State

**Canonical location:** `docs/project-continuity/`
**Last verified:** **2026-11-26** for Git/publication/collaboration facts (§1 and §1.1); validation and project status previously verified **2026-11-15** (still current where re-stated).

> This file answers: *where is the project right now?*
> Update it at the end of every working session (documentation governance in `PROJECT_OPERATING_SYSTEM.md` §13).

---

## 1. Verified repository facts

**Git rows below re-verified 2026-11-26; all other rows verified 2026-11-15 and retained as history.** Current published state: see §1.1.

| Item | Value |
| --- | --- |
| Branch | `feature/dashboard-copilot` (**published integration branch**) |
| HEAD | `b15f9a04671a04710458e77ea837fb4e61379296` (2026-11-26) |
| HEAD subject / date | `docs: publish agent entry point, continuity set, ADRs and topic docs` — 2026-11-26 |
| vs `origin/feature/dashboard-copilot` | **in sync — 0 ahead / 0 behind** (11 commits published 2026-11-26, `8aebf76..b15f9a0`) |
| Total commits on branch | 57 (first: `161304d` 2026-03-06 `first roovia commit`) |
| Remote | `git@github.com:HusseinAbdow/roovia.git` — two heads (`feature/dashboard-copilot`, `main`), zero tags |
| Other local branches | `development`, `main` (ahead 2 of cached `origin/main`), `feature/analytics-dashboard`, `backup-before-roovia-reset` — **none pushed** |
| Stash | `stash@{0}: On dashboard-copilot: WIP before Roovia analytics rollback review` — contains `lib/screens/alerts_screen.dart` (2-line change) and `lib/screens/house_dashboard_screen.dart` (775-line diff); stash total `+409 / −368`. **Untouched — do not drop or apply casually.** |
| Tracked files | 244 |

### The 10 commits that were unpushed at 2026-11-15 — PUBLISHED 2026-11-26

*Historical list, retained as recorded. These 10 commits plus documentation commit `b15f9a0` were pushed to `origin/feature/dashboard-copilot` on 2026-11-26 (owner-approved fast-forward `8aebf76..b15f9a0`).*
```
d1423d9 2026-11-02 build: isolate staging and production Firebase
4da1089 2026-11-02 security: restrict private user document access
ea2c936 2026-10-30 feat: use public profiles for expense notifications
6e4a90d 2026-10-30 feat: use public profiles for user screens
660b14d 2026-10-30 feat: use public profiles for expense payers
df4a4b0 2026-10-30 feat: resolve member names from public profiles
37f7344 2026-10-21 security: make user_profiles client-read-only
8b9e5ca 2026-10-21 feat: add trusted public profile sync projection
f42ae89 2026-10-20 feat: register with the unclaimed username sentinel
0262999 2026-10-20 feat: integrate trusted username Callables into profile editing
```

### Working tree at 2026-11-15 (PRESERVED — do not discard)

**Modified (tracked):**
- `.vscode/settings.json` — cmake source path updated to the current project location.
- `analysis_options.yaml` — adds an `analyzer.exclude` list (`build/**`, `android/**`, `ios/**`, `web/**`, `windows/**`, `macos/**`, `linux/**`). Inserted under a `linter.rules:` key; YAML is accepted by the analyzer (verified: `flutter analyze --no-pub` → no issues).
- `android/gradle.properties` — Flutter migrator flags `android.builtInKotlin=false`, `android.newDsl=false`.

**Untracked:**
- `AGENTS.md` (root — created Phase 2D.15)
- `docs/AI_CONTEXT.md`, `docs/ANALYTICS.md`, `docs/ARCHITECTURE.md`, `docs/CLOUD_FUNCTIONS.md`, `docs/FIRESTORE_STRUCTURE.md`, `docs/NOTIFICATION_SYSTEM.md`, `docs/PAYMENT_SYSTEM.md`, `docs/PROJECT_VISION.md`, `docs/ROADMAP.md`, `docs/SERVICES.md`, `docs/UI_GUIDELINES.md`
- `docs/changelog/` (1 file), `docs/decisions/` (ADR-001…005)
- `docs/project-continuity/` (canonical set: 5 continuity docs from 2D.14 + `PROJECT_DOCUMENTATION_INDEX.md` and `AI_SESSION_HANDOFF.md` from 2D.15)
- `test/firestore_rules/username_rules_test.js`

**Gitignored but present locally:** `docs/legacy-markdown/`, `android/app/src/production/google-services.json`, `android/local.properties`, `functions/node_modules/`, `build/`, `.dart_tool/`.

> **2026-11-26 update:** every documentation file listed above was committed in `b15f9a0` (with the `SUPERSEDED` banner in `docs/PROJECT_MASTER_CONTEXT.md`) and published — that part of the "do not commit" note is now historical.
> **Still uncommitted and preserved (verified 2026-11-26):** `M .vscode/settings.json`, `M analysis_options.yaml`, `M android/gradle.properties`, untracked `test/firestore_rules/username_rules_test.js`, and `stash@{0}`. Do not stage, commit, or discard them without owner instruction.

### 1.1 Current verified state and collaboration status (2026-11-26)

**Published integration branch:** `feature/dashboard-copilot`
- **Integration branch for new task branches (as of 2026-11-26):** `feature/dashboard-copilot` — cut every per-task `feature/*` branch from it (D-020 §16.2 rule 1). Confirm the name in the `ASSIGN`; the owner may name a different branch at any time.
- Remote HEAD: `b15f9a04671a04710458e77ea837fb4e61379296` — verified with `git ls-remote origin refs/heads/feature/dashboard-copilot` on 2026-11-26; identical to local HEAD (0 ahead / 0 behind).
- Publish event: owner-approved `git push origin feature/dashboard-copilot` → `8aebf76..b15f9a0` (fast-forward, no force). Pre-push checks recorded in `PROJECT_DEVELOPMENT_LOG.md`.
- The branch now carries the complete documentation set, so a fresh clone of `feature/dashboard-copilot` contains `AGENTS.md` and all seven `docs/project-continuity/` files.
- **Not published:** local `main` (`948c797`, 2 commits), `development`, `feature/analytics-dashboard`, `backup-before-roovia-reset`, and all tags. Remote `main` is at `a6d1d15` — **never fetched locally**; inspect with an owner-approved `git fetch origin main` before any `main` work.

**Collaboration / onboarding status:**
- A second developer has collaborator access; the onboarding basis is the published documentation set plus this file.
- **D-020 is in force (2026-11-26):** work begins only on an explicit Product Owner `ASSIGN` → `PLAN` → `IMPLEMENT` → `TEST` → `SUBMIT PR` → **stop** at `TASK COMPLETED — AWAITING PRODUCT OWNER REVIEW` → owner review → owner integrates → owner authorizes the next task. One active task at a time; roadmap items and `PROPOSED` decisions are not authorization; new contributors start with **read-only recovery**.
- **No task has been assigned under D-020 yet.** Nothing may start until the Product Owner assigns one.

**Validation refresh (2026-11-26, actual output):**
- `flutter analyze --no-pub` → **No issues found** (28.0s).
- `flutter test --no-pub` → **132 passed, 1 failed** (the known `test/widget_test.dart` counter baseline).
- Emulator JS suite executed for the first time in a recorded session → **8 passed, 2 failed**: `username_rules_test.js` (untracked; encodes a rejected rules-only design and cannot pass against current rules) and `username_audit_test.js` (blocked because `firebase.json` has no `emulators.auth` block — configuration gap, not a code defect).
- Android builds and Firebase deployment checks: **not run** (deployment state remains `UNKNOWN`).

---

## 2. Current development phase

**Phase 2D — security hardening & backend trust layer, now winding down; product/UX phase not yet started.**

The most recent work (Oct–Nov 2026) completed a coherent security arc:
public-profile projections → trusted username Callables → private user-document hardening → Android environment isolation.

The owner has since discussed a **strategy pivot** toward an early-access pilot plus a UI/brand-first work order. Both are recorded as **DISCUSSED / PROPOSED** (see `PROJECT_DECISION_LOG.md` D-013, D-015) — **not approved, not implemented.**

---

## 3. Completed and validated milestones

Legend: **[I]** implemented in source · **[C]** committed · **[T]** tested (test evidence) · **[D]** deployed to Firebase (requires deployment verification) · **[P]** planned only

| Milestone | Status | Evidence |
| --- | --- | --- |
| Auth + profile + avatar pipeline | [I][C] | `auth_service`, `user_service`; covered by Dart tests |
| House create/discover/join + join requests | [I][C] | `house_service`, `join_by_invite_test.dart` |
| Real-time house chat + unread metadata | [I][C] | `chat_service` |
| Billing state machine + payment proofs (PDF) | [I][C][T] | `expense_service`, `expense_participant_test.dart`, rules tests |
| Canonical notification pipeline + FCM relay | [I][C][T] | `fcm_service`, `notification_rules_test.js` |
| Scheduled bill reminders (hourly) | [I][C] | `processBillReminders` |
| Analytics Phase 1 (read-only service) | [I][C][T] | `analytics_service`, `analytics_service_test.dart`, `financial_analytics_test.dart` |
| Public profile projection `user_profiles` (backend) | [I][C][T] | commits `8b9e5ca`, `37f7344`; `public_profile_sync_test.js` |
| Cross-user reads migrated to `user_profiles` | [I][C][T] | commits `df4a4b0`, `660b14d`, `6e4a90d`, `ea2c936`; `user_profile_public_test.dart`, `expense_payer_profile_test.dart`, `expense_notification_profile_test.dart` |
| Private `users/{uid}` hardened (owner-only get, no list, no delete) | [I][C][T] | commit `4da1089`; `privacy_rules_test.js` |
| Trusted username Callables + fail-closed gate | [I][C][T] | commits `0262999`, `f42ae89`; `username_service_test.dart`, `username_service_test.js` — **gate remains OFF** |
| Trusted `joinByInvite` Callable | [I][C][T] | commit `ac5576b`; `invites_test.js` |
| Transactional `house_public` projection | [I][C][T] | commit `cf302d3`; `house_public_test.js` |
| Android staging/production flavor + `FIREBASE_ENV` isolation | [I][C][T] | commit `d1423d9`; `firebase_environment_test.dart` (7 tests) |
| Username audit + public-profile backfill tooling (emulator-only) | [I][C][T] | commits `28e903b`, `fc264d9`, `8aebf76`; `scripts/username_audit.js`, `scripts/public_profile_backfill.js` |
| Emulator-based rules/JS test suite (10 files) | [I][C] | `test/**/*.js` — **not re-run in the 2026-11-15 audit** |

---

## 4. Validation results (2026-11-15 — Phase 2D.14 baseline, re-run in Phase 2D.15)

| Command | Result |
| --- | --- |
| `flutter analyze --no-pub` | **No issues found** — Phase 2D.14: 17.3s; **re-run Phase 2D.15: 8.2s, same result** |
| `flutter test --no-pub` | **132 passed, 1 failed** (133 total) — same result in both 2D.14 and 2D.15 runs |
| Failing test | `test/widget_test.dart` → "Counter increments smoke test" — stale Flutter template test expecting a counter UI that no longer exists. **Known baseline failure** (previously reported as "46 passed + 1 legacy widget_test failure"; the suite has since grown to 132 passing). |
| Emulator/JS rules tests | **NOT RUN** in either session (requires `npx firebase-tools emulators:exec ...` from `functions/`, per each test file header) |
| Android build (staging/production) | **NOT RUN** — no build artifacts created; prior reports claim production debug build success and staging fail-closed behavior, which is **consistent with source** but not re-verified |
| Flutter/Dart toolchain | Flutter 3.47.5 stable (Dart 3.13.4) |

---

## 5. Security status

| Control | State (verified 2026-11-15) |
| --- | --- |
| `users/{uid}` private document rules | **Hardened** — `get` self only, `list: false`, strict create/update allowlists, `delete: false` |
| `user_profiles/{uid}` | **Client read-only** — backend trigger is the only writer |
| `house_public/{houseId}` | **Client read-only** — backend trigger is the only writer |
| `usernames/{name}` | **Client read-only** — reservation map design evaluated, client writes intentionally denied |
| Username service gate (`config/usernameService.enabled`) | **OFF (must stay off)** — Callables fail closed with `failed-precondition` |
| Notification creation | **Constrained producer envelope** with deterministic IDs; server-only types not client-creatable |
| Participant financial fields | **Restricted** — leader reads all; member reads/updates own only, via explicit allowlist |
| Storage proofs | Owner/participant only, PDF only, ≤ 12 MB, ≤ 3 files |
| Storage avatars | Self-owned, image only, ≤ 5 MB; legacy path retained |
| `house_images` Storage rules | **Permissive scaffolding** (known, documented) |
| Client account deletion | **Does not exist** — rules comment requires a future Admin-SDK backend |
| Credentials in repo | None exposed; `google-services.json` gitignored; **do not paste keys into docs** |
| Production deployment of new rules/functions | **Not performed / not verified** — see §6 |

---

## 6. Firebase deployment status

| Item | State |
| --- | --- |
| `.firebaserc` default project | `roovia-app` (production) |
| `roovia-staging` project | **Does not exist yet** (planned; `stagingFirebaseOptions == null`) |
| `firestore.rules` / `storage.rules` in repo | Current and hardened locally |
| Deployed rules state | **UNKNOWN — not verified this session** (no Firebase CLI/network check performed). Assume the repo rules may be **ahead of production** until verified. |
| Functions: `sendPushOn*`, `processBillReminders` | Historically present; deployment state **not re-verified** |
| Functions: `claimUsername`, `changeUsername`, `joinByInvite`, `syncHousePublic`, `syncUserPublicProfile` | Source headers state **"local backend, NOT deployed"** → treat as **not deployed** |
| Backfill/audit scripts (`scripts/*.js`) | Emulator-only tooling, not deployed |
| Data deletion | **None performed. None approved.** |

---

## 7. Android readiness

**Verified in source:**
- Flavors `staging` / `production` with `.staging` application-id suffix and distinct app labels.
- Gradle flavor/env mismatch guard throws on mismatch; default env when no dart-define is `staging`.
- Centralized env resolution + project-id assertion in `lib/firebase_environment.dart`.
- Production `google-services.json` present locally; staging credentials absent (staging build **fails closed**).
- Production application id: `com.roovia.app`; planned staging id: `com.roovia.app.staging`.

**Not done / blocking a real release:**
- No release keystore — release builds sign with **debug keys** (explicit TODO in `android/app/build.gradle.kts`).
- No Play Store listing, signing setup, or release pipeline.
- No crash reporting / telemetry.
- Firebase options configured for **Android only**.
- Staging Firebase project never created.
- Builds were **not** re-run in this session.

**Android MVP readiness — PLANNING ESTIMATE ONLY (not a measured metric):**
- *Debug-installable MVP on a real device:* **~70–80%** — core flows, rules, tests and env isolation exist; missing release signing, store packaging, crash reporting and field validation.
- *Store-shippable MVP:* **~35–45%** — keystore, listing, policy/privacy requirements, staged rollout and update process are all outstanding, plus the unresolved pilot-environment decision.
These numbers are a rough planning aid derived from the checklist above, **not** from measurement.

---

## 8. Implementation status summary (implemented vs committed vs tested vs deployed vs planned)

- **Implemented + committed + unit/rules-tested locally:** everything in §3 with [I][C][T].
- **Implemented + committed, NOT locally re-tested this session:** emulator JS suite (files exist, not executed 2026-11-15).
- **Implemented + committed, NOT deployed:** username Callables, `joinByInvite`, `syncHousePublic`, `syncUserPublicProfile` (per source headers).
- **Planned / proposed, NOT implemented:** early-access pilot strategy (D-013), UI/brand/design-system direction (D-015), staging Firebase project (D-012 — project never created), house-deletion cascade, profile `bio` modeling, feed/notifications shell screens, cross-platform Firebase options.
- **Explicitly prohibited without approval:** push, deploy, data deletion, enabling the username gate, branch surgery.

---

## 9. Pending tasks

1. **Owner decision required:** early-access pilot direction (**D-013**) — does `roovia-app` become pilot + long-term production, or is a separate staging project still required?
2. **Owner decision required:** UI/brand direction (**D-015**) — approve/deny the "modern premium friendly-social" direction and the proposed work order.
3. ~~Re-run the emulator-based JS rules tests and record results.~~ **Done 2026-11-26** — 8 passed / 2 failed (results in §1.1). Follow-ups now pending: decide the fate of the untracked `test/firestore_rules/username_rules_test.js` (fails against current rules), and approve adding an `emulators.auth` block to `firebase.json` so `username_audit_test.js` can run.
4. Verify what is actually deployed in Firebase (rules + functions) vs the repository.
5. When approved: UI/UX audit → logo/brand → design system → onboarding → dashboard redesign → core screens → polish.
6. House-deletion cascade gap; release signing; crash reporting (all awaiting priority confirmation).
7. **Under D-020:** no implementation work may begin until the Product Owner assigns a task. Candidate tasks (not authorization): documentation reconciliation C-1 → C-2 → C-3 (documentation-only), and the two owner decisions above.

---

## 10. Known failures / open issues

| Item | Notes |
| --- | --- |
| `test/widget_test.dart` "Counter increments smoke test" | **Fails by design of the stale template.** Known baseline; only fix if that becomes the approved task. |
| Emulator JS tests | **Re-run 2026-11-26:** 8 passed, 2 failed (`username_rules_test.js` — untracked, rejected design; `username_audit_test.js` — missing `emulators.auth` config). See §1.1. |
| `docs/` topic files dated 2026-07-17 | Predate the Oct/Nov security work. Known stale points: `FIRESTORE_STRUCTURE.md` and root `PROJECT_MASTER_CONTEXT.md` still say *any signed-in user can read user documents* (now false), and no topic doc mentions `user_profiles`, `house_public`, or `usernames`. **Rules and code are authoritative.** |
| `functions/publicProfile.js` header | Says client writes to `user_profiles` are still possible; `firestore.rules` now denies them. Header comment is stale — rules are authoritative. |
| `currentHouseId` | Read in join logic, no visible write path — legacy/incomplete guard. |
| House deletion cascade | Does not cascade to expenses, messages, notifications, storage. |
| Notification `create` breadth | Constrained but complex; depends on deterministic IDs and rule tests staying green. |
| Storage cleanup | Best-effort — orphaned files possible. |
| Unread counts | Timing-sensitive (`lastSeenAt` server timestamps). |
| Root `PROJECT_CONTEXT_FOR_CHATGPT.md` | Contains a 2026-09-26 crash post-mortem (payment rejection dialog controller disposal) — historical, keep. |

---

## 11. Unresolved decisions

See `PROJECT_DECISION_LOG.md`. Currently open:
- **D-013** Early-access pilot environment & data strategy — `DISCUSSED / PROPOSED`
- **D-015** UI/brand/design-system direction — `PROPOSED` (recommendation only)
- Whether a separate `roovia-staging` project is still needed (open question inside D-013, related to D-012) — `PROPOSED`
- Username gate enablement — **explicitly not approved** (keep OFF)
- Profile `bio` as a first-class modeled field — `PROPOSED`, unresolved
- True feed surface vs alerts+house views — `PROPOSED`, unresolved

---

## 12. Immediate next task

> **Obtain two owner decisions before any feature work:**
> 1. **D-013** — confirm the pilot environment strategy (use `roovia-app` as pilot+production, or still create `roovia-staging`).
> 2. **D-015** — confirm or replace the UI/brand direction and approve the first work item (a **complete UI/UX audit**, documentation/analysis only).
>
> Then start the **UI/UX audit** as the first development task, per the owner's stated priority order.
> Nothing else should begin until those decisions are recorded.
>
> **D-020 gate (added 2026-11-26):** even once those decisions are recorded, no task begins without an explicit Product Owner `ASSIGN`, exactly one task at a time, stopping at `TASK COMPLETED — AWAITING PRODUCT OWNER REVIEW`. A new contributor's first step is read-only recovery until assigned.

---

## 13. Daily development tracker (owner's preferred format — fill in each session)

```
DATE:            <YYYY-MM-DD>
BRANCH/HEAD:     <branch> @ <short-hash>
TASK:            <one focused task>

DONE TODAY
  - <completed item>            [verified by: <command/test>]
  - ...

BLOCKED / WAITING
  - <item> → needs <owner decision / approval / environment>

TOMORROW (next task)
  - <single next task>

VALIDATION
  flutter analyze --no-pub : <actual result>
  flutter test    --no-pub : <actual result: N passed, M failed>
  emulator JS tests        : <actual result or "not run">

ANDROID MVP READINESS (PLANNING ESTIMATE — not a measured metric)
  debug-installable : ~<n>%   store-shippable : ~<n>%

RISKS / NOTES
  - <risk, unknown, or preserved working-tree state>
```

---

## 14. Session record — Phase 2D.15 (2026-11-15, documentation only)

**Task:** establish permanent documentation maintenance + AI handoff governance.

**Created:** root `AGENTS.md`; `docs/project-continuity/PROJECT_DOCUMENTATION_INDEX.md` (34 Markdown files inventoried, conflicts C-1…C-10); `docs/project-continuity/AI_SESSION_HANDOFF.md` (sections A–H).
**Updated:** `PROJECT_OPERATING_SYSTEM.md` (§4 inspection list, §8 file table, §12 handoff list, new §13 documentation governance, §14 maintenance checklist, §15 ChatGPT collaboration protocol); `PROJECT_CURRENT_STATE.md` (this record); `PROJECT_DEVELOPMENT_LOG.md` (append-only entry).
**Corrected:** decision-ID cross-references in this file (pilot = **D-013**, UI/brand = **D-015**, staging = **D-012** — previously mis-referenced as D-010/D-011/D-009 from the 2D.14 session).

**Validation re-run (actual):** `flutter analyze --no-pub` → **No issues found** (8.2s) · `flutter test --no-pub` → **132 passed, 1 failed** (`widget_test.dart` counter baseline) · emulator JS tests **not run** · builds **not run**.

**Nothing else changed:** no source, Firebase, Android, rules, functions, or data changes; no commits, pushes, deployments, deletions, branch/stash operations. All pre-existing modifications, untracked files, and `stash@{0}` preserved.

**Documentation maintenance checklist (this session):**
```
[ ] Current state updated                     -> DONE
[ ] Development log updated                   -> DONE
[ ] Decision log reviewed                     -> DONE (no status changes)
[ ] Relevant technical documentation updated  -> NOT REQUIRED (no technical truth changed)
[ ] Documentation index updated if necessary  -> DONE (created)
[ ] Handoff updated                           -> DONE (created)
[ ] Git state verified                        -> DONE
```
