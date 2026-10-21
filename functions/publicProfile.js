// Phase 2D.13G.1 trusted public-profile projection (local backend, NOT deployed).
//
// Maintains user_profiles/{uid} from the authoritative users/{uid} document.
// This Admin-SDK projection is not yet the only writer: clients can still
// write their own profile under firestore.rules. Client writes MUST be
// restricted before this trigger is deployed (security gate, 2D.13G).
//
// Public schema (explicit six-field allowlist, mirrors firestore.rules
// validPublicProfile() and scripts/public_profile_backfill.js):
//   uid, name, username, profileImageUrl, bio, updatedAt
// Explicitly NEVER copied: email, fcmToken, profileImageStoragePath,
// currentHouseId, rating, inviteCode, membership pointers, or any unknown
// field on users/{uid}.
//
// Field normalization (same policy as the backfill):
//   - name: trimmed; '' -> 'Member'; longer than 80 -> truncated.
//   - username: trimmed/lowercased; only published when it matches the
//     public format AND usernames/{username} exists with the same uid.
//     Every other case (missing, invalid, legacy-unreserved, foreign-owned)
//     publishes the explicit unclaimed sentinel '' (rules-legal since
//     2D.13D). A valid-looking string on users/{uid} is never trusted:
//     that document allows unvalidated self-writes.
//   - profileImageUrl: trimmed; longer than 2048 -> ''.
//   - bio: preserved verbatim from the current public profile (truncated to
//     the 500-character schema bound); '' when the profile does not exist.
//     Bio is never sourced from the private document.
//   - updatedAt: server timestamp, written only when something changed.
//
// Ordering/reliability: the handler ignores event payloads and re-derives
// the projection from CURRENT committed state inside a transaction. Every
// redelivery, reordering, or retry therefore converges to the latest commit.
// Repeated invocation with unchanged inputs performs no write (idempotent),
// so it cannot churn updatedAt or race the username Callables' mirror.
//
// Deletes: removing users/{uid} never deletes user_profiles/{uid} (chat
// senders, expense participants, member lists, and analytics reference it,
// and the rules deliberately forbid profile deletes). The handler fails
// closed by leaving the last committed profile intact.
//
// No new dependencies: firebase-admin/firestore (FieldValue) only.

const { FieldValue } = require('firebase-admin/firestore');

// Mirrors firestore.rules validPublicProfile().
const PUBLIC_PROFILE_KEYS = ['uid', 'name', 'username', 'profileImageUrl', 'bio', 'updatedAt'];
const USERNAME_RE = /^[a-z0-9_]{3,20}$/;
const FALLBACK_DISPLAY_NAME = 'Member';
const MAX_NAME_LENGTH = 80;
const MAX_IMAGE_URL_LENGTH = 2048;
const MAX_BIO_LENGTH = 500;

function asString(value) {
  return typeof value === 'string' ? value.trim() : '';
}

function normalizeName(value) {
  const name = asString(value);
  if (name === '') {
    return FALLBACK_DISPLAY_NAME;
  }
  return name.slice(0, MAX_NAME_LENGTH);
}

function normalizeImageUrl(value) {
  const url = asString(value);
  return url.length > MAX_IMAGE_URL_LENGTH ? '' : url;
}

function normalizeUsername(value) {
  const username = asString(value).toLowerCase();
  return USERNAME_RE.test(username) ? username : '';
}

function normalizeBio(value) {
  return typeof value === 'string' ? value.slice(0, MAX_BIO_LENGTH) : '';
}

// Pure constructor for one public profile. The caller must have already
// resolved `username` against its reservation; nothing else from `userRaw`
// is ever read.
function buildPublicProfile(uid, userRaw, existingProfile) {
  const user = userRaw && typeof userRaw === 'object' ? userRaw : {};
  const existing =
    existingProfile && typeof existingProfile === 'object' ? existingProfile : null;
  return {
    uid: String(uid),
    name: normalizeName(user.name),
    username: normalizeUsername(user.username),
    profileImageUrl: normalizeImageUrl(user.profileImageUrl),
    bio: existing === null ? '' : normalizeBio(existing.bio),
    updatedAt: FieldValue.serverTimestamp(),
  };
}

// True when the stored profile already equals the projection (updatedAt
// excluded: it only needs to exist, not be rewritten on every invocation).
// Extra/missing keys also force a rewrite so the schema converges exactly
// to the allowlist.
function isUnchanged(existing, next) {
  if (!existing || typeof existing !== 'object') {
    return false;
  }
  if (Object.keys(existing).length !== PUBLIC_PROFILE_KEYS.length) {
    return false;
  }
  for (const key of PUBLIC_PROFILE_KEYS) {
    if (key === 'updatedAt') {
      if (existing.updatedAt === undefined || existing.updatedAt === null) {
        return false;
      }
      continue;
    }
    if (existing[key] !== next[key]) {
      return false;
    }
  }
  return true;
}

// Handles one users/{uid} write event by projecting CURRENT committed state
// inside a transaction. Event snapshots are intentionally ignored (same
// pattern as handleHouseWrite). All reads happen before the single write.
async function handleUserWrite(db, uid) {
  const id = String(uid);
  const userRef = db.collection('users').doc(id);
  const profileRef = db.collection('user_profiles').doc(id);

  return db.runTransaction(async (tx) => {
    const userSnap = await tx.get(userRef);
    const profileSnap = await tx.get(profileRef);

    if (userSnap.exists !== true) {
      // Fail closed: keep the last committed public profile.
      return { uid: id, status: 'skipped-missing-user' };
    }

    const next = buildPublicProfile(
      id,
      userSnap.data() || {},
      profileSnap.exists === true ? profileSnap.data() || {} : null,
    );

    if (next.username !== '') {
      const reservationSnap = await tx.get(db.collection('usernames').doc(next.username));
      const reservation =
        reservationSnap.exists === true ? reservationSnap.data() || {} : null;
      if (!reservation || reservation.uid !== id) {
        next.username = '';
      }
    }

    if (profileSnap.exists === true && isUnchanged(profileSnap.data() || {}, next)) {
      return { uid: id, status: 'unchanged' };
    }

    tx.set(profileRef, next);
    return { uid: id, status: profileSnap.exists === true ? 'updated' : 'created' };
  });
}

module.exports = {
  FALLBACK_DISPLAY_NAME,
  MAX_BIO_LENGTH,
  MAX_IMAGE_URL_LENGTH,
  MAX_NAME_LENGTH,
  PUBLIC_PROFILE_KEYS,
  USERNAME_RE,
  buildPublicProfile,
  handleUserWrite,
  isUnchanged,
  normalizeBio,
  normalizeImageUrl,
  normalizeName,
  normalizeUsername,
};
