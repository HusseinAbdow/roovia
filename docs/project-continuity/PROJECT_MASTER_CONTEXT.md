# Roovia — Project Master Context

**Canonical location:** `docs/project-continuity/`
**Purpose:** explain Roovia to an AI encountering the project for the first time.
**Verified against source:** 2026-11-15 (repository inspection; see `PROJECT_CURRENT_STATE.md` for exact branch/HEAD).

> This document describes **what Roovia is and how it is built**.
> For how to work on it, see `PROJECT_OPERATING_SYSTEM.md`.
> For exact current progress, see `PROJECT_CURRENT_STATE.md`.
> For why specific choices were made, see `PROJECT_DECISION_LOG.md`.

---

## 1. Project identity

**Roovia** is a Flutter + Firebase application for **shared households**: people living together (roommates, students, small communities) who need to manage membership, shared expenses, payment proof, reminders, chat, and notifications without manual chasing.

- Repository path: `/home/hussein/Desktop/Projects/flutter_projects/Roovia/roovia`
- Remote: `git@github.com:HusseinAbdow/roovia.git`
- App identity (Android): `com.roovia.app`
- Firebase production project: `roovia-app`
- Language/platform: Dart / Flutter (Android first), Node 20 Cloud Functions, Firestore, Storage, FCM

**Vision:** make shared housing feel organized, transparent, and trustworthy — a *house-operations system* (discover a house → join → track costs → send bills → confirm payment → keep everyone informed), not a generic social app.

**Problem solved:** roommate coordination is repetitive and trust-dependent. Costs must be understood before commitment; bills need requesting, tracking and confirming without repeated reminders; payment evidence needs consistent review; everyone needs a central place for house updates; and trust needs clear records, role boundaries and predictable behavior.

**Target users:** small houses, student apartments, and eventually larger shared communities. Primary UI locale context is Turkey (Bartın district location constants in `lib/constants/bartin_locations.dart`).

**Scope filter:** if a feature does not solve a real roommate problem (membership clarity, cost visibility, settlement, reminders, trust, accountability), it is probably out of scope.

---

## 2. Technical stack

| Layer | Technology |
| --- | --- |
| Client | Flutter (Dart SDK `^3.10.7`), Material 3 |
| Firebase client SDKs | `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`, `firebase_messaging`, `cloud_functions` |
| Local notifications | `flutter_local_notifications` (+ linux variant) |
| Media | `image_picker`, `image_cropper`, `flutter_image_compress`, `file_picker`, `cached_network_image` |
| Backend | Cloud Functions (Node 20), `firebase-functions` ^4.4.1, `firebase-admin` ^11.10.1 |
| Rules testing | `@firebase/rules-unit-testing` + `firebase-tools` (emulator), dev deps in `functions/package.json` |
| Analytics/testing | `flutter_test`; `intl`, `url_launcher` |

Linting: `flutter_lints` via `analysis_options.yaml` (a working-tree edit currently adds analyzer excludes for `build/**` and platform folders — verified clean: `flutter analyze --no-pub` reports no issues).

---

## 3. Architecture

### Layering
- **Screens/widgets** — presentation and navigation only.
- **Services** — all business logic and Firebase I/O (`lib/services/`).
- **Models** — Firestore → typed Dart normalization (`lib/models/`).
- **Cloud Functions** — cross-user fan-out, trusted mutations, scheduled automation (`functions/`).
- **Security rules** — `firestore.rules` (447 lines), `storage.rules` (65 lines).

### Bootstrap (`lib/main.dart`)
1. `Firebase.initializeApp(options: FirebaseEnvironmentConfig.options)` — environment-resolved options.
2. Registers the FCM background handler and reads the cold-start notification payload.
3. Declarative auth home (`resolveAuthHome`): splash / login / main / error. Stream errors never resolve to signed-out.
4. Notification taps are stashed until auth resolves, then deep-link to `ExpenseDetailScreen` (by `expenseId`) or `ChatScreen` (by `houseId`).
5. Theme: Material 3, dark green `0xFF0B3D2E` primary, light green `0xFFB9E8C9` secondary, `0xFFF7FAF8` scaffold background.

### Navigation
`lib/screens/main_screen.dart` is the authenticated shell: bottom navigation (Home, Search, Alerts, Profile) with a center create-house action.

### Service layer (domain split)
`auth_service`, `user_service`, `house_service`, `chat_service`, `expense_service`, `fcm_service`, `analytics_service`, `username_service`, `invite_parsing`.

**Rule:** any change to Firestore/Auth/Storage/Messaging behavior starts in the matching service, not in a screen.

### Model layer
`user_model`, `house_model`, `join_request_model`, `message_model`, `expense_model`, `expense_participant`, `payment_proof`, `financial_analytics`.

### Key screens
`login_screen`, `sign_up_screen`, `main_screen`, `house_dashboard_screen`, `house_detail_screen`, `create_house_screen`, `search_screen`, `chat_screen`, `chat_inbox_screen`, `expense_screen`, `expense_detail_screen`, `analytics_screen` (+ `screens/analytics/*` sections), `alerts_screen`, `notifications_screen`, `feed_screen`, `profile_screen`, `edit_profile_screen`, `user_profile_screen`, `payment_proof_submission_sheet`.

Active production surfaces: HouseDashboard, Search, Alerts, Profile, Expense/ExpenseDetail, Chat, Analytics.
Shell/legacy surfaces (present, not primary): `FeedScreen`, `NotificationsScreen`, `ChatInboxScreen`.

---

## 4. Firebase architecture

### Environment selection (centralized, verified in source)
- `lib/firebase_environment.dart` reads the `FIREBASE_ENV` Dart define (default **`staging`**), parses `staging|production`, and resolves options.
  - `staging` → expects project **`roovia-staging`**
  - `production` → expects project **`roovia-app`**
  - Throws `FirebaseEnvironmentException` if options are missing or the project id does not match.
- `lib/firebase_options.dart` — production options (Android configured; iOS/web/desktop throw `UnsupportedError`).
- `lib/firebase_options_staging.dart` — **intentionally `null`** ("Generate these options from roovia-staging; never reuse production values").
- Android (`android/app/build.gradle.kts`): product flavors on dimension `environment`
  - `staging` → `applicationIdSuffix ".staging"`, app name "Roovia Staging"
  - `production` → app name "Roovia"
  - A `gradle.taskGraph.whenReady` guard **fails the build** when `FIREBASE_ENV` does not match the requested flavor (`assemble|bundle{Staging|Production}{Debug|Release|Profile}`); with no dart-define it defaults to `staging`.
- `google-services.json` exists only at `android/app/src/production/` (gitignored, local machine). There is **no** `src/staging/` directory.
- `.firebaserc` default project: `roovia-app`. `firebase.json` wires `functions/`, `firestore.rules`, `storage.rules`.

### Firestore collections (authoritative access model from `firestore.rules`)

| Path | Purpose | Client access |
| --- | --- | --- |
| `users/{uid}` | **Private** profile: name, email, username, avatar pointers, `fcmToken`, rating | `get` self only; **`list` denied**; create strict allowlist (username must be `''`); update limited to presentation fields + FCM token; **delete denied** (no client account deletion) |
| `user_profiles/{uid}` | **Public projection**: `uid, name, username, profileImageUrl, bio, updatedAt` | signed-in read only; **no client writes** (backend trigger only) |
| `house_public/{houseId}` | **Public discovery summary**: `houseId, name, city, district, description, rentTotal, electricityTotal, waterTotal, internetTotal, maxMembers, memberCount, discoverable, updatedAt, sourceUpdatedAt` | signed-in read only; **no client writes** |
| `usernames/{normalizedUsername}` | Username ownership reservation map | signed-in read only; **no client writes** (design evaluated, not enabled for clients) |
| `houses/{houseId}` | House identity, `members`, `leaderId`, invite code, location, monthly totals | signed-in read; create requires creator as sole member; update/delete leader-only |
| `join_requests/{requestId}` | Join lifecycle (`pending/accepted/rejected`) | create by requester; read requester/leader; update leader |
| `house_chats/{houseId}/messages/{messageId}` | Real-time house chat | members/leader read+write |
| `house_user_meta/{houseId}_{userId}` | Unread tracking (`lastSeenAt`) | self-scoped + membership check |
| `house_expenses/{expenseId}` | Bill root + reminder counters, `status` `pending|confirmed` | members/leader read; leader creates/updates/deletes |
| `house_expenses/{expenseId}/participants/{userId}` | Per-user settlement + proof state | leader reads all; member reads **own** only; member submit path is an explicit field allowlist (`memberPaidSubmission`) |
| `user_notifications/{uid}/notifications/{nid}` | **Canonical** in-app notification feed | self read/update/delete; **create** only via a strict producer envelope with **deterministic document IDs** |

Additional trusted collections written by Admin SDK (bypass rules): `config/usernameService` (migration gate).

### Notification model
- Firestore notification document = source of truth; FCM = delivery only.
- Deterministic IDs, e.g. `{expenseId}_{recipientUid}_bill_created`, `..._payment_proof_submitted_{revision}`, `..._payment_proof_approved_{revision}`, `..._payment_confirmed_batch`, `..._bill_settled` / `..._bill_settled_batch`.
- Client-create rules reject `pushSentAt` / `pushFailedAt` / `pushMessageId` / `pushErrorCode` and pin financial values to the authoritative expense/participant documents.
- Server-only types (`chat_message`, `bill_due_*`) are written via Admin SDK and are never client-creatable.
- Relay writes `pushSentAt`/`pushMessageId` on success, `pushFailedAt`/`pushErrorCode` on failure, and clears dead tokens.

### Storage (`storage.rules`)
- `users/{uid}/profile/**` — avatars: signed-in read; self write; image content; **< 5 MB**.
- `profile_images/{uid}/**` — legacy avatar path (compatibility).
- `bills/{billId}/payments/{userId}/proofs/**` — payment proofs: owner or participant only; **PDF only** for current uploads; **< 12 MB**; up to 3 files per submission.
- `house_images/{houseId}/**` — **permissive future scaffolding**, not a backed feature.

### Cloud Functions (`functions/`, Node 20; 8 exports)

| Export | Trigger | Role |
| --- | --- | --- |
| `sendPushOnHouseChatMessage` | Firestore `onCreate` chat message | Fan-out push to house members (excludes sender) |
| `sendPushOnUserNotification` | Firestore `onCreate` notification | Relay canonical notification doc to FCM |
| `processBillReminders` | Pub/Sub `every 1 hours` | Due-soon / due-tomorrow / overdue reminder windows with cooldowns |
| `claimUsername` | HTTPS Callable | Transactional username claim (gate-protected) |
| `changeUsername` | HTTPS Callable | Transactional rename (gate-protected) |
| `syncHousePublic` | Firestore `onWrite` on `houses` | Projects `house_public` from current committed house state (transactional, idempotent) |
| `syncUserPublicProfile` | Firestore `onWrite` on `users` | Projects `user_profiles` (six-field allowlist; username only if reserved to that uid) |
| `joinByInvite` | HTTPS Callable | Server-side invite-code resolution + join-request creation; returns minimal context only |

Modules: `index.js` (565 lines), `housePublic.js`, `invites.js`, `publicProfile.js`, `usernames.js`.

**Deployment note:** header comments in `usernames.js`, `invites.js`, and `publicProfile.js` state **"local backend, NOT deployed."** Treat the newer Callable/projection functions as **not deployed** until deployment is verified and approved. See `PROJECT_CURRENT_STATE.md` for what was and was not re-verified.

---

## 5. Core functionality (what the app does)

1. **Accounts** — Firebase Auth sign-up/in/out; profile document creation and recovery; username rules (lowercase, 3–20 chars, `[a-z0-9_]`); avatar upload (crop → compress → upload → replace/delete old).
2. **Houses** — create with invite code, membership, location (Bartın), monthly cost totals; discovery by name/district; invite-code join; join-request approval by leader.
3. **Dashboard** — membership, house details, invite code, cost summary, analytics entry.
4. **Chat** — real-time per-house messages with unread metadata.
5. **Expenses/billing** — leader creates a bill; owner auto-confirmed; participants `pending → paid → confirmed`; batch confirmation; reminder metadata on the bill root.
6. **Payment proof** — up to 3 PDFs, ≤ 12 MB each; approve/reject with reason; rejection rolls state back and best-effort deletes files; legacy image proofs remain readable.
7. **Notifications** — canonical Firestore inbox (`AlertsScreen`) + FCM push relay + local notifications + deep-link routing; scheduled reminders from Cloud Functions.
8. **Analytics (Phase 1)** — `AnalyticsService` computes read-only insights from existing data; **no** rollup collections, no aggregation backend.

### Billing state machine
- Expense root: `pending` → `confirmed` (terminal).
- Participant: `pending` → `paid` (proof submitted) → `confirmed` (approved) or back to `pending` (rejected).
- Rules pin the exact field allowlist for member submissions and leader transitions.

---

## 6. Authentication and security model

- **Auth:** Firebase Auth. Sign-up creates the Auth user and the `users/{uid}` profile, then signs out and returns to login (current behavior documented in the master context). Sign-in can rebuild a fallback profile from Auth data if the document is missing.
- **Roles:** leader/member split (no large role hierarchy). Leader: create house, adjudicate join requests, edit costs, rename chat, create bills, approve/reject proofs, batch confirm, delete house. Member: view member-only details, join, chat, receive notifications, submit own proof, read own notifications.
- **Trust boundary:** anything crossing users goes through a trusted backend (Cloud Function/Callable) or is constrained by rules that reference authoritative documents. Client dual-writes of projections are explicitly forbidden by rules comments.
- **Fail-closed patterns:** username service gate (`config/usernameService.enabled !== true` → deny), bounded legacy username scan (limit 5 → reject rather than guess), environment mismatch → build/runtime throw.
- **Known security posture (verified in rules/source):**
  - Private `users/{uid}` hardened (owner-only get, no list, no delete).
  - `user_profiles` / `house_public` / `usernames` client-read-only.
  - Notification creation constrained to a validated producer envelope.
  - Participant financial fields restricted (leader or self).
  - Storage proofs restricted to owner/participant with type+size limits.
- **Explicitly not present:** client account-deletion path (rules comment: a future flow must be an Admin-SDK backend handling membership, expenses and FCM cleanup); crash reporting; analytics/telemetry.

---

## 7. Android application structure

```
android/
  app/
    build.gradle.kts          # namespace+applicationId com.roovia.app, flavors, env guard, Java 17, desugaring
    src/main/                 # manifest, MainActivity (kotlin), resources, launcher icons
    src/production/           # google-services.json (gitignored, present locally)
    src/debug/, src/profile/  # standard Flutter overlays
    (no src/staging/ directory — staging credentials absent by design)
  gradle.properties           # JVM args, network resilience, Flutter-migrator flags
  build.gradle.kts, settings.gradle.kts, gradle/wrapper/
```

- `minSdk`/`targetSdk`/`compileSdk` come from the Flutter Gradle plugin defaults.
- Release builds currently sign with **debug keys** (`signingConfig = signingConfigs.getByName("debug")` + TODO comment) — **no production signing configured**.
- App label comes from flavor `resValue` ("Roovia" / "Roovia Staging").
- Permissions in the manifest: `READ_EXTERNAL_STORAGE` (≤32), `READ_MEDIA_IMAGES`, `POST_NOTIFICATIONS`; UCrop activity registered.
- iOS/macOS/Windows/Linux/Web shells exist (Flutter scaffolding) but Firebase options are **not** configured for them.

---

## 8. Major constraints

1. **Android first.** iOS is not configured and is not a current target.
2. **Staging project does not exist yet.** `roovia-staging` is planned; `stagingFirebaseOptions` is `null`, so staging builds fail closed by design.
3. **Username migration gate is OFF** (`config/usernameService` absent/false). Keep it off until separately approved.
4. **Newer backend functions are marked NOT deployed** in source headers; do not assume they run in production.
5. **Release signing is debug-key based.** No store-ready release path.
6. **No data deletion without approval**, including "old test data" — inspect dependencies first.
7. **Legacy compatibility must be preserved** until migrations are actually complete (legacy field names on `houses`, legacy avatar paths, legacy image proofs, legacy username mirrors).
8. **Documentation drift is a real risk:** several topic docs are dated 2026-07-17 and predate the October/November 2026 security work. When in doubt, read the rules and the code.
9. **Deterministic IDs and the service/model split are load-bearing** — do not casually rename collections, split notification pipelines, or move logic into widgets.
10. **Firestore cost discipline:** bounded queries, subcollections for per-participant/per-message data, no always-on listeners without UI need, no analytics rollup collections in Phase 1.

---

## 9. Long-term direction

- **Early-access pilot (DISCUSSED / PROPOSED — not approved):** invite a small group of neighbors to use Roovia while development continues; observe real usage; collect feedback; iterate; distribute stable updates later. Open question: whether `roovia-app` becomes both pilot and long-term production, or whether a separate staging project is still needed. Risks and open decisions are recorded in `PROJECT_DECISION_LOG.md` (D-010) — do not treat this as approved strategy.
- **UI/brand direction (RECOMMENDED, not approved):** complete UI/UX audit → logo/brand identity → design system → onboarding → dashboard redesign → core screen redesign → visual polish. A "modern, premium, friendly-social" direction was recommended by ChatGPT; the owner has **not** finalized the visual identity.
- **Product roadmap:** finish analytics dashboard UI, replace placeholder surfaces, close house-deletion cascade gap, tighten cross-platform Firebase config, decide on profile `bio` modeling, keep reminder/indexing decisions under review.
- **Scale intent:** keep the house-management model capable of growing to larger communities without replacing the data model.

---

## 10. First-contact checklist for a new AI

1. Read `PROJECT_OPERATING_SYSTEM.md` (how to work) → `PROJECT_CURRENT_STATE.md` (where things stand) → this file (what the system is).
2. Read `PROJECT_DECISION_LOG.md` before proposing anything that touches an already-decided area.
3. Run `git status`, `git log --oneline -30`, `git branch -vv`, `git stash list`.
4. Read the actual files for the area you will touch — especially `firestore.rules` and `functions/`.
5. Assume nothing in `docs/` is newer than the code unless you check.
6. Ask before pushing, deploying, deleting data, or enabling the username gate.
