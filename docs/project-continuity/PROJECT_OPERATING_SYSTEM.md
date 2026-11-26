# Roovia — Project Operating System

**Canonical location:** `docs/project-continuity/`
**Audience:** any AI assistant (ChatGPT, OpenCode, or future tools) working on Roovia.
**Status:** ACTIVE. This document defines *how* work is done. It does not describe product architecture (see `PROJECT_MASTER_CONTEXT.md`) or current progress (see `PROJECT_CURRENT_STATE.md`).

---

## 1. Why this document exists

Roovia development is spread across three tools:

| Tool | Role |
| --- | --- |
| **ChatGPT** (owner's session) | Architecture, planning, reasoning, reviewing, option analysis, development guidance |
| **OpenCode** (agent in the repository) | Repository inspection, implementation, test execution, reporting |
| **Git** | Source-of-code history and rollback safety |
| **Documentation (`docs/`)** | Permanent continuity — the only memory that survives a conversation |

Conversational AI has no memory between sessions. **The repository plus this documentation set is the only durable project memory.** Every session must leave the docs in a state where a completely fresh AI can resume work without the owner re-explaining the project.

---

## 2. Collaboration responsibilities

### ChatGPT responsibilities
- Explain trade-offs, challenge weak proposals, identify architectural risk.
- Propose plans, not silent implementations.
- Review results reported by OpenCode and check them against the documentation.
- Never claim a change was made without evidence from the repository.

### OpenCode responsibilities
- Inspect the real repository before making any claim.
- Implement only the explicitly approved scope of one task.
- Run the relevant tests and report the **actual** output (pass/fail counts, error text).
- Update documentation as part of finishing a task, not as a separate afterthought.
- Refuse to perform destructive or irreversible operations without explicit approval.

### Owner responsibilities
- Approve scope, approvals for push/deploy/delete, and strategic direction.
- Resolve decisions marked `PROPOSED` / `DISCUSSED`.
- Keep credentials out of the repository.
- **Assign one task at a time** (`ASSIGN` in §16), review each submitted PR, integrate it, and explicitly authorize the next task. Nothing starts without that assignment.

### Hard rule
**No tool may represent a proposal as an approved decision, or an intention as a completed result.**

---

## 3. Development workflow (mandatory)

Every non-trivial task follows this loop:

```
UNDERSTAND / INSPECT
  → ANALYZE / CHALLENGE
  → PLAN
  → APPROVE
  → IMPLEMENT
  → VALIDATE
  → DOCUMENT
  → REVIEW
  → HANDOFF
  → CONTINUE
```

1. **UNDERSTAND / INSPECT** — Read the relevant source files, rules, functions, tests, and docs first. `git status`, `git log`, and file contents beat memory.
2. **ANALYZE / CHALLENGE** — State assumptions and risks. If the proposal is weak, say so and explain why. Do not agree to be agreeable.
3. **PLAN** — Produce a short, scoped plan: files touched, behavior change, test plan, rollback note.
4. **APPROVE** — Wait for owner approval on anything beyond a trivial, clearly-in-scope fix.
5. **IMPLEMENT** — Only the approved scope. No drive-by refactors.
6. **VALIDATE** — Run `flutter analyze --no-pub` and `flutter test --no-pub` (and emulator-based JS rules tests when rules/functions change). Report real output.
7. **DOCUMENT** — Update the affected canonical doc(s) in place in the same change.
8. **REVIEW** — Diff review: confirm nothing unrelated changed, no secrets added.
9. **HANDOFF** — Update `PROJECT_CURRENT_STATE.md` (branch, HEAD, status, next task) so the next session can resume.
10. **CONTINUE** — Only after handoff **and explicit Product Owner authorization** (§16), start the next task. Never take a task on your own initiative.

**One focused development task at a time.** Do not batch unrelated changes. §3 is the *technical* loop inside one task; §16 is the *owner-facing gate* that decides when a task may begin and when it must stop.

---

## 4. Inspection requirements

Before writing code or docs, inspect:

- `AGENTS.md` (root entry point) and `docs/project-continuity/AI_SESSION_HANDOFF.md` (previous session)
- `git status` (including untracked and stashed work), `git log --oneline -30`, `git branch -vv`, `git stash list`
- `README.md` and any project context files
- `docs/project-continuity/PROJECT_DOCUMENTATION_INDEX.md` (which docs are authoritative or stale), then the full `docs/` tree as needed
- `firestore.rules`, `storage.rules`
- `functions/` (all exported functions, not just `index.js`)
- Flutter structure: `lib/main.dart`, `lib/services/`, `lib/models/`, `lib/screens/`
- Android configuration: `android/app/build.gradle.kts`, `android/gradle.properties`, `android/app/src/*/`
- Firebase environment configuration: `lib/firebase_environment.dart`, `lib/firebase_options*.dart`, `.firebaserc`, `firebase.json`
- Tests: `test/` (Dart) and `test/**/*.js` (emulator-based)
- Any existing project instructions

**Never assume existing documentation is current.** Docs lag code. When a doc and the source disagree, the **source wins for behavior**, and the doc must be corrected.

**Never expose credentials or secrets** in docs, logs, commits, or reports. `android/app/src/*/google-services.json`, `android/local.properties`, API keys, and keystores are gitignored — keep them that way.

---

## 5. Planning and approval rules

| Class of change | Approval needed |
| --- | --- |
| Documentation-only edits inside `docs/` | No (still must not contradict source) |
| Bug fix within one obvious scope | Preferred, but may proceed if clearly safe and reported |
| New feature / behavior change | Explicit plan + owner approval |
| Firestore rules or Storage rules change | Explicit plan + owner approval + emulator tests |
| Cloud Functions change | Explicit plan + owner approval |
| Anything touching data | Explicit plan + owner approval |
| Git push, deploy, data deletion, branch surgery | **Explicit owner approval, always** |

Plans must name: goal, files to change, risk, validation steps, and what will *not* be touched.

Under the Product Owner task-authorization lifecycle (§16, decision D-020), the `ASSIGN` message for a task **is** the explicit approval required above for that task's plan (where a plan is required), its commit, and the push of its PR branch. It approves nothing outside the assigned scope.

---

## 6. Testing and validation standards

- **Baseline (verified 2026-11-15):** `flutter analyze --no-pub` → no issues; `flutter test --no-pub` → 132 passed, 1 failed (`test/widget_test.dart` "Counter increments smoke test", a stale Flutter template test that is a **known, accepted baseline failure**).
- Run `flutter analyze --no-pub` and `flutter test --no-pub` before reporting any task complete.
- Changes to `firestore.rules`, `storage.rules`, or `functions/**` require the emulator-based JS tests under `test/` (see file headers for the exact `npx firebase-tools emulators:exec ...` command). These were **not** re-run in the 2026-11-15 audit.
- Report **actual** results. Never write "tests pass" without the command output.
- Do not "fix" the baseline `widget_test.dart` failure unless that is the approved task; it is a known baseline.

---

## 7. Git safety

- Work only on your per-task `feature/*` branch (§16.2 rule 1). The approved integration branch named in `PROJECT_CURRENT_STATE.md` §1.1 is never a working branch; `main` is never a working branch either. Last verified integration branch: `feature/dashboard-copilot`.
- **Never push without explicit approval.** Last verified 2026-11-26: `feature/dashboard-copilot` is in sync with origin at `b15f9a0`. A task assignment covers only that task's PR branch (§16).
- Do not commit unless explicitly asked to commit.
- Never run `git reset`, `rebase`, `merge`, `checkout <other-branch>`, `clean`, or destructive stash operations without explicit approval.
- Preserve unrelated working-tree modifications and untracked files exactly as found.
- Preserve existing stashes (`git stash list`) — do not drop or apply them casually.
- Inspect `git diff` before and after your own edits to prove you changed only what you intended.
- Commit messages follow the existing style: `feat:`, `fix:`, `security:`, `build:`, `chore:`, `docs:` prefixes.

---

## 8. Documentation maintenance

Canonical directory: **`docs/project-continuity/`** — seven files:

| File | Purpose | Update cadence |
| --- | --- | --- |
| `PROJECT_OPERATING_SYSTEM.md` | How AI assistants must work on Roovia: workflow, approvals, testing, Git safety, documentation governance, and the Product Owner task lifecycle (§16) | on policy change |
| `PROJECT_MASTER_CONTEXT.md` | What Roovia *is*: vision, architecture, stack, models | on architecture/schema/stack change |
| `PROJECT_CURRENT_STATE.md` | Where the project *is right now*: branch, phase, status, next task | **end of every session** |
| `PROJECT_DECISION_LOG.md` | What was *decided*, with status and evidence | when a decision changes status |
| `PROJECT_DEVELOPMENT_LOG.md` | Chronological history of significant work (**append-only**) | **end of every meaningful session** |
| `PROJECT_DOCUMENTATION_INDEX.md` | Inventory, authority level, and staleness of **all** repository Markdown | when a document is added/removed/re-statused |
| `AI_SESSION_HANDOFF.md` | Mandatory OpenCode ↔ ChatGPT handoff (sections A–H) | **end of every meaningful session** |

Entry point for agents: root **`AGENTS.md`**. Full inventory of every Markdown file (including topic, ADR, changelog, legacy and root docs): `PROJECT_DOCUMENTATION_INDEX.md`.

Rules:

- **Update in place.** Do not fork a second copy of the same information.
- `PROJECT_MASTER_CONTEXT.md` and `PROJECT_CURRENT_STATE.md` change often; the Operating System and Decision Log change only when policy or decisions change.
- The Development Log is **append-only** and must never rewrite past entries.
- Topic docs in `docs/` (`ARCHITECTURE.md`, `FIRESTORE_STRUCTURE.md`, `CLOUD_FUNCTIONS.md`, `SERVICES.md`, etc.) remain the detailed reference for their subject. If a topic doc conflicts with `docs/project-continuity/PROJECT_MASTER_CONTEXT.md`, correct **both** and record the correction in the Development Log.
- `docs/PROJECT_MASTER_CONTEXT.md` (the older, tracked root-level copy dated 2026-07-01) is **historical**; `docs/project-continuity/PROJECT_MASTER_CONTEXT.md` is canonical.
- `docs/legacy-markdown/` is explicitly historical and gitignored.
- Record dates as `YYYY-MM-DD`. Never invent dates, hashes, counts, or test results.
- **Flag before you fix.** When you find stale or conflicting documentation outside your approved scope, record it in `PROJECT_DOCUMENTATION_INDEX.md` (status + inconsistency) and in the session handoff instead of silently editing many files.

---

## 9. Uncertainty handling

- Separate **verified** (observed in source/tests this session) from **reported** (from earlier sessions) from **unknown**.
- Mark unknowns as `UNKNOWN` rather than guessing.
- If an instruction depends on an assumption, state the assumption and ask.
- Estimates must be labeled **planning estimates, not measured metrics** (especially Android MVP readiness).
- If you cannot verify something (no network, no emulator, no Firebase access), say so explicitly.

---

## 10. Security requirements

- Never expose production credentials, API keys, `google-services.json` contents, keystores, or tokens in docs, commits, chat output, or logs.
- Never weaken `firestore.rules` / `storage.rules` to make a demo work.
- Keep private data private: `users/{uid}` is owner-only; `user_profiles/{uid}`, `house_public/{houseId}`, and `usernames/{name}` are backend-written projections — clients read only.
- Keep the username migration gate (`config/usernameService`) **disabled** until the owner separately approves enabling it.
- New cross-user flows go through trusted backends (Cloud Functions / Callables), never through client-only dual writes.
- Treat any proposed rule relaxation as a security change requiring explicit approval.

---

## 11. Deployment restrictions

- **No deployment without explicit owner approval** (Firestore rules, Storage rules, Cloud Functions, any Firebase project change).
- **No data deletion without explicit owner approval** — including "obviously old test data". Inspect dependencies first.
- Android release signing currently uses debug keys (`android/app/build.gradle.kts`); no Play Store release path is approved yet.
- Environment selection is centralized (`FIREBASE_ENV` + Android flavor guard). Never hardcode a Firebase project into a screen or service.
- Prefer Android first; iOS is not configured and is out of scope until the owner says otherwise.

---

## 12. Session recovery and handoff

At the end of a session (or when another AI takes over), leave the repository in a recoverable state:

1. `git status` clean of surprises — all pre-existing modifications and untracked files still present.
2. `PROJECT_CURRENT_STATE.md` updated: date, branch, HEAD, what was validated, what is pending, the immediate next task.
3. `PROJECT_DEVELOPMENT_LOG.md` appended with the session's significant events.
4. `PROJECT_DECISION_LOG.md` updated only if a real decision changed status.
5. `PROJECT_DOCUMENTATION_INDEX.md` updated if any document was added, removed, or re-statused.
6. `AI_SESSION_HANDOFF.md` rewritten for this session (sections A–H, verified facts only).
7. A short handoff message to the owner: what changed, what was verified, what is next.

**A new AI must be able to recover the project from `docs/project-continuity/` alone.** If it cannot, the handoff is incomplete.

---

## 13. Documentation governance (mandatory)

The repository is the authoritative source of project truth. Documentation exists to make the repository understandable across ChatGPT conversations, OpenCode sessions, future AI providers, and human developers.

### 13.1 Beginning of session — read before writing

1. Read root `AGENTS.md`.
2. Read `PROJECT_CURRENT_STATE.md` (current phase, next task).
3. Read `PROJECT_DECISION_LOG.md` (what is decided vs proposed).
4. Read `PROJECT_DOCUMENTATION_INDEX.md` (which document is authoritative and which is stale).
5. Read `AI_SESSION_HANDOFF.md` — especially **section H (ChatGPT briefing)** for the previous session's context.
6. Inspect the relevant technical documents for the area you will touch (`firestore.rules`, `storage.rules`, `functions/`, matching topic docs).
7. Verify repository state: `git status`, `git log --oneline -30`, `git branch -vv`, `git stash list`.

### 13.2 During development — keep documentation honest

- **Identify affected documentation** as part of the plan, before implementing.
- **Update documentation when implementation changes its technical truth** — in the same change, not later.
- **Record significant decisions** in `PROJECT_DECISION_LOG.md` with correct status (`PROPOSED` → `DISCUSSED` → `APPROVED` → `IMPLEMENTED` → `VERIFIED`).
- **Flag stale or conflicting documentation** in `PROJECT_DOCUMENTATION_INDEX.md` (status + known inconsistency) and in the session handoff.
- **Never** update unrelated documents merely to create activity.
- **Never** present a proposal as an approved decision, or an intention as a completed result.

### 13.3 End of session — mandatory documentation close-out

Complete the checklist in §14, then:

1. Update `PROJECT_CURRENT_STATE.md`.
2. Append to `PROJECT_DEVELOPMENT_LOG.md` (append-only).
3. Review `PROJECT_DECISION_LOG.md` — update only if a decision actually changed.
4. Update affected technical/topic documentation (only those whose technical truth changed).
5. Update `PROJECT_DOCUMENTATION_INDEX.md` if any document was added, removed, or re-statused.
6. Update `AI_SESSION_HANDOFF.md` (sections A–H, verified facts only).
7. **Report all documentation changes** in the final session message to the owner, with actual validation results.

---

## 14. Documentation maintenance checklist

Copy this checklist into the session handoff and mark every item **DONE**, **NOT REQUIRED**, or **BLOCKED**.

```
[ ] Current state updated                     -> DONE | NOT REQUIRED | BLOCKED
[ ] Development log updated                   -> DONE | NOT REQUIRED | BLOCKED
[ ] Decision log reviewed                     -> DONE | NOT REQUIRED | BLOCKED
[ ] Relevant technical documentation updated  -> DONE | NOT REQUIRED | BLOCKED
[ ] Documentation index updated if necessary  -> DONE | NOT REQUIRED | BLOCKED
[ ] Handoff updated                           -> DONE | NOT REQUIRED | BLOCKED
[ ] Git state verified                        -> DONE | NOT REQUIRED | BLOCKED
```

Rules for marking:
- **DONE** — completed this session, with evidence.
- **NOT REQUIRED** — nothing in the session changed the truth that item covers (say why).
- **BLOCKED** — could not be completed (name the blocker; usually an owner decision).

---

## 15. ChatGPT collaboration protocol

**ChatGPT does not have automatic access to the local repository.** It only sees what is pasted or attached to the conversation.

Therefore:

1. **ChatGPT must request the latest `docs/project-continuity/AI_SESSION_HANDOFF.md`** when continuing a conversation — never rely on remembered state.
2. **OpenCode must provide updated context** at handoff: the current handoff file, and `PROJECT_CURRENT_STATE.md` when status changed.
3. **Supply the relevant documents on request** when detailed source review is needed (e.g. `firestore.rules` excerpts, a topic doc, the decision log, or actual source files).
4. **ChatGPT must challenge inconsistencies** between what it is told, the documentation, and any supplied source — and must not smooth them over.
5. **No implementation may proceed on unsupported historical assumptions.** If a claim cannot be traced to the repository, current docs, or an owner statement, treat it as `UNKNOWN` and verify or ask.
6. ChatGPT produces plans and reviews; OpenCode performs repository work. Neither may fabricate approvals, test results, commits, or deployment states.

---

## 16. Product Owner task authorization and development continuation (permanent)

**Decision:** **D-020**, `APPROVED` by the Product Owner on 2026-11-26. This section governs **who starts work and when work stops**. It sits around §3: §3 is the technical loop *inside* one task, §16 is the owner-facing gate *around* tasks.

### 16.1 The lifecycle

```
ASSIGN → PLAN → IMPLEMENT → TEST → SUBMIT PR → STOP → OWNER REVIEW → OWNER INTEGRATES → OWNER AUTHORIZES NEXT TASK
```

| Stage | Who | What happens |
| --- | --- | --- |
| **ASSIGN** | Product Owner | Names one task, its scope and constraints. **The only thing that authorizes work to begin.** |
| **PLAN** | Developer / agent | Short plan (goal, files, risk, validation, out-of-scope). Wait for approval whenever §5 requires it. |
| **IMPLEMENT** | Developer / agent | Only the assigned scope. No drive-by refactors, no adjacent fixes. |
| **TEST** | Developer / agent | `flutter analyze --no-pub`, `flutter test --no-pub`, emulator JS tests when rules/functions change. Report **actual** output. |
| **SUBMIT PR** | Developer / agent | Commit, push the task branch, open the pull request **with the approved integration branch as its base**, send the completion report (files changed, validation results, PR link). |
| **STOP** | Developer / agent | End with the exact line: `TASK COMPLETED — AWAITING PRODUCT OWNER REVIEW` |
| **OWNER REVIEW** | Product Owner | Reviews the PR; may request changes — the *same* task returns to PLAN. |
| **OWNER INTEGRATES** | Product Owner | Merges the PR. **Contributors never merge their own PRs.** |
| **OWNER AUTHORIZES NEXT TASK** | Product Owner | Explicit `ASSIGN` for the next task. Nothing starts before this. |

### 16.2 Rules

1. **Dedicated branch per task.** Every assigned task starts on its **own new `feature/<task-slug>` branch, cut from the latest approved integration branch**. Implementing directly on the integration branch or on `main` is **prohibited** — the integration branch is never a working branch. Its current name comes from `PROJECT_CURRENT_STATE.md` §1.1 or from the owner's `ASSIGN` — never from memory.
2. **One active authorized task at a time** per contributor. No parallel "quick" tasks.
3. **The stopping condition is exact.** After the PR and the completion report, output `TASK COMPLETED — AWAITING PRODUCT OWNER REVIEW` and stop. Do not start anything else — including documentation cleanups noticed while finishing.
4. **Planning is not authorization.** Weekly planning, roadmap reviews, backlog grooming, estimating, and decision-log discussions produce **candidates only**. A roadmap item, a `PROPOSED`/`DISCUSSED` decision (e.g. D-013, D-015), or a "next task" recommendation written in `PROJECT_CURRENT_STATE.md` is **not** an assignment and must not be started.
5. **Only an `ASSIGN` authorizes implementation**, and only for the named task.
6. **Requested changes** raised by the owner during review belong to the **same** task: re-enter PLAN → IMPLEMENT → TEST, push to the same task branch, update the PR, and stop again with the same line. A change request never authorizes a different task.
7. **Unexpected discoveries** (a defect elsewhere, a stale document, an unrelated failing test, a conflict, a secret found in history): **do not fix it inside the current task.** Report it in the completion report or session handoff as a candidate task and ask the owner whether to fold it into the current scope or queue it. If it blocks the assigned task, stop and ask.
8. **PR submission is included in the assignment.** Committing and pushing the assigned task's branch and opening the PR need no separate approval. Everything else still does: other branches, `main`, tags, merges, rebases, resets, deploys, data changes, GitHub settings (D-017).
9. **Contributors never integrate.** No self-merge, no merging `main`, no branch surgery — the owner integrates.
10. **Handoff still applies at every stop point** (§12, §13.3) so the next session can resume read-only.

### 16.3 Onboarding — new developer or new agent

1. **Read-only recovery first.** Clone the repository, then read `AGENTS.md`, this file, `PROJECT_CURRENT_STATE.md`, `PROJECT_DECISION_LOG.md`, `AI_SESSION_HANDOFF.md`, and `PROJECT_DOCUMENTATION_INDEX.md`; inspect `git status`, `git log --oneline -30`, `git branch -vv`, `git stash list`. **Change nothing** — no stage, commit, push, branch, merge, or file edit — until the first task is assigned.
2. **Wait for `ASSIGN`.** The first task arrives explicitly from the Product Owner; nothing in the repository authorizes work by itself.
3. Run the lifecycle for that task and stop at `TASK COMPLETED — AWAITING PRODUCT OWNER REVIEW`.
4. The owner reviews, integrates, and authorizes the next task — then the cycle repeats.
