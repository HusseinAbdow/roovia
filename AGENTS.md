# AGENTS.md — Instructions for Coding Agents Working on Roovia

**Audience:** every coding agent that touches this repository (OpenCode, future AI providers, and any tool that reads `AGENTS.md`).
**Status:** ACTIVE. Last reviewed: 2026-11-15.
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

## While working

8. **Follow approval requirements** — see the approval table in `PROJECT_OPERATING_SYSTEM.md` §5. Anything touching rules, functions, data, or new behavior needs explicit owner approval first.
9. **Implement only the approved scope.** One focused task at a time. No drive-by refactors, no unrelated cleanup, no scope creep.
10. **Run relevant validation** before reporting completion: `flutter analyze --no-pub` and `flutter test --no-pub` (plus the emulator JS tests when `firestore.rules`, `storage.rules`, or `functions/**` change). Report the **actual** command output — pass/fail counts and error text. Never claim unverified success.
11. **Update affected documentation** when implementation changes its technical truth, in the same change, and record significant decisions in the decision log.
12. **Produce a session handoff** — update `docs/project-continuity/AI_SESSION_HANDOFF.md` at the end of every meaningful session, plus `PROJECT_CURRENT_STATE.md` and an appended entry in `PROJECT_DEVELOPMENT_LOG.md`.

---

## Safety restrictions (always in force)

- **No commits** unless explicitly asked. **No pushes, no deployments, no data deletions, no migrations** without explicit owner approval.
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
