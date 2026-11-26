# AGENTS.md — Instructions for Coding Agents Working on Roovia

**Audience:** every coding agent that touches this repository (OpenCode, future AI providers, and any tool that reads `AGENTS.md`).
**Status:** ACTIVE. Last reviewed: 2026-11-26 (added mandatory Product Owner task authorization).
**Authority:** this file is the entry point. The detailed rules live in `docs/project-continuity/`. Where this file and the continuity documents disagree, the continuity documents win; where any document and the source code or security rules disagree, **the source and rules win**.

---

## Before beginning any work (mandatory)

1. **Read the project continuity instructions** — `docs/project-continuity/PROJECT_OPERATING_SYSTEM.md` (how work is done).
2. **Verify Git state** — `git status`, `git log --oneline -30`, `git branch -vv`, `git stash list`, and the current `HEAD`. Never rely on a remembered branch, hash, or working-tree state.
3. **Read the decisions** — `docs/project-continuity/PROJECT_DECISION_LOG.md`. Do not reopen or contradict an `APPROVED`/`IMPLEMENTED` decision; do not treat a `PROPOSED`/`DISCUSSED` item as approved.
4. **Consult the documentation index** — `docs/project-continuity/PROJECT_DOCUMENTATION_INDEX.md` to find the right document before reading many files, and to know which documents are stale.
5. **Review the previous handoff** — `docs/project-continuity/AI_SESSION_HANDOFF.md` (section H is written for the next planning session).
6. **Inspect actual source before relying on documentation.** Docs lag code. Read the real files for the area you touch (`lib/`, `functions/`, `firestore.rules`, `storage.rules`, `android/`, `test/`).
7. **Read current state** — `docs/project-continuity/PROJECT_CURRENT_STATE.md` for phase, pending work, and the immediate next task.

## Task authorization (mandatory) — Product Owner controlled

Development proceeds only through the owner-approved lifecycle (permanent rule, decision **D-020**):

```
ASSIGN → PLAN → IMPLEMENT → TEST → SUBMIT PR → STOP → OWNER REVIEW → OWNER INTEGRATES → OWNER AUTHORIZES NEXT TASK
```

- **Exactly one active authorized task at a time.** The Product Owner's `ASSIGN` names the task and its scope. Nothing else is authorized.
- **One dedicated branch per task.** Create a **new `feature/<task-slug>` branch cut from the latest approved integration branch** — the name is whatever `PROJECT_CURRENT_STATE.md` §1.1 or the `ASSIGN` states, never a remembered value. **Never implement directly on the integration branch or on `main`**; those are never working branches.
- **Never start a second task** — including a "quick fix", a "while I am here" cleanup, or an item already listed on a roadmap — until the owner has reviewed the submitted PR, integrated it, and **explicitly authorized the next task**.
- **PLAN before touching files.** Submit a short plan (goal, files to change, risk, validation steps, what will *not* be touched) and wait for approval whenever `PROJECT_OPERATING_SYSTEM.md` §5 requires it.
- **TEST before submitting.** Run `flutter analyze --no-pub` and `flutter test --no-pub` (plus the emulator JS tests when `firestore.rules`, `storage.rules`, or `functions/**` change) and report the **actual** output.
- **SUBMIT PR** — commit and push only the assigned task's branch and open a pull request **targeting the approved integration branch as its base**. That push is part of the authorized task; it does **not** authorize any other push, merge, rebase, reset, deploy, deletion, tag, or branch operation (D-017 still applies to everything else).
- **STOP with this exact line** after the completion report and PR link — then do nothing else:
  `TASK COMPLETED — AWAITING PRODUCT OWNER REVIEW`
- **Roadmap items, future-task lists, and `PROPOSED`/`DISCUSSED` decisions are not authorization.** Only an explicit `ASSIGN` from the Product Owner starts work (weekly planning produces candidates, not approvals).
- **Requested changes and unexpected discoveries** (owner feedback on the PR, a defect elsewhere, a stale document, an unrelated failing test): report them. Fold them into the current task only if the owner says so; otherwise record them as candidates and wait. Never silently expand scope.
- **A new developer or agent must begin with read-only recovery** — inspect Git state and the continuity documents, change nothing — until the Product Owner assigns the first task.

Full governance: `docs/project-continuity/PROJECT_OPERATING_SYSTEM.md` §16.

## While working

8. **Follow approval requirements** — see the approval table in `PROJECT_OPERATING_SYSTEM.md` §5. Anything touching rules, functions, data, or new behavior needs explicit owner approval first.
9. **Implement only the approved scope.** One focused task at a time. No drive-by refactors, no unrelated cleanup, no scope creep.
10. **Run relevant validation** before reporting completion: `flutter analyze --no-pub` and `flutter test --no-pub` (plus the emulator JS tests when `firestore.rules`, `storage.rules`, or `functions/**` change). Report the **actual** command output — pass/fail counts and error text. Never claim unverified success.
11. **Update affected documentation** when implementation changes its technical truth, in the same change, and record significant decisions in the decision log.
12. **Produce a session handoff** — update `docs/project-continuity/AI_SESSION_HANDOFF.md` at the end of every meaningful session, plus `PROJECT_CURRENT_STATE.md` and an appended entry in `PROJECT_DEVELOPMENT_LOG.md`.

---

## Safety restrictions (always in force)

- **No commits** unless explicitly asked. **No pushes, no deployments, no data deletions, no migrations** without explicit owner approval. A Product Owner task assignment (`ASSIGN`) authorizes the commit and branch push that submit *that one task's* PR; every other push, deploy, deletion, or migration still needs separate explicit approval.
- **No branch switching, `git reset`, `rebase`, `merge`, `clean`, or stash operations** (drop/apply/stash-push) without explicit owner approval.
- **Preserve all existing working-tree modifications, untracked files, and stashes exactly as found.** They belong to the owner.
- **Never expose secrets** — API keys, `google-services.json` contents, keystores, tokens, passwords. Keep gitignored secrets gitignored; never paste them into docs, commits, logs, or chat output.
- **Never weaken `firestore.rules` or `storage.rules`** to make a feature or demo work. Rule changes are security changes: plan + approval + emulator tests required.
- **Keep the username migration gate OFF** (`config/usernameService.enabled` must not be set true) until the owner separately approves enabling it.
- **Do not delete data** — including "old test data" — without inspection and explicit approval.
- **Cross-user flows go through trusted backends** (Cloud Functions / Callables), never client-only dual writes to projection collections (`user_profiles`, `house_public`, `usernames`).
- **Android first.** iOS/desktop/web Firebase configuration is out of scope unless the owner says otherwise.
- **Distinguish proposals from decisions.** Never write `APPROVED`/`VERIFIED` without evidence. Estimates must be labeled **planning estimates, not measured metrics**.
- **Never invent** dates, commit hashes, test counts, approvals, deployment states, or completion status.

## Documentation rules

- Canonical continuity documents live in `docs/project-continuity/` (see `PROJECT_DOCUMENTATION_INDEX.md` for the full inventory and authority hierarchy).
- Update documents **in place**; do not fork duplicates.
- `PROJECT_DEVELOPMENT_LOG.md` is **append-only**.
- Do not update unrelated documents merely to create activity.
- Flag stale or conflicting documentation in the index and the session handoff instead of silently "fixing" everything.

## Reference

| I need to know… | Read |
| --- | --- |
| How to work on Roovia | `docs/project-continuity/PROJECT_OPERATING_SYSTEM.md` |
| What Roovia is | `docs/project-continuity/PROJECT_MASTER_CONTEXT.md` |
| Where the project stands | `docs/project-continuity/PROJECT_CURRENT_STATE.md` |
| What was decided | `docs/project-continuity/PROJECT_DECISION_LOG.md` |
| What happened historically | `docs/project-continuity/PROJECT_DEVELOPMENT_LOG.md` |
| Which doc to read / which is stale | `docs/project-continuity/PROJECT_DOCUMENTATION_INDEX.md` |
| Latest session state | `docs/project-continuity/AI_SESSION_HANDOFF.md` |
