// Firestore rules tests for the Phase 2D.2 public-data security foundation.
//
// New collections (no application migration yet):
//   user_profiles/{uid}  -> public directory (signed-in read, NO client writes
//                           since 2D.13G.2; trusted backend/Admin SDK
//                           projection only, unverified usernames stay '')
//   house_public/{id}    -> discovery summaries (signed-in read, NO client
//                           writes; backend sync required - see below)
//   usernames/{name}     -> reservation map (evaluated, NOT enabled: client
//                           writes stay denied to prevent unlimited squatting.
//                           Reservation authority is the username Callables in
//                           functions/usernames.js.)
//
// Hardened in 2D.13I.2:
//   users/{uid} is owner-only by document ID, has no client list, validates
//   registration and allowed self-updates, and denies client deletes.
//
// Preserved (regression guards in this file):
//   houses/{houseId} permissions are unchanged.
//
// Backend notes (do NOT implement here):
//   house_public must mirror authoritative houses/{houseId} via a trusted
//   backend (Cloud Function onWrite houses -> house_public). Rules cannot
//   force atomic dual-writes or cascading deletes, so client writes stay
//   denied even for well-formed shapes.
//   usernames needs an atomic claim+profile batch (getAfter both ways) once
//   clients dual-write; until then standalone claims stay denied.
//
// Run with the Firestore emulator:
//   cd functions && npx firebase-tools emulators:exec --only firestore \
//     --project roovia-rules-test "node ../test/firestore_rules/privacy_rules_test.js"
//
const { initializeTestEnvironment, assertSucceeds, assertFails } = require(
  '@firebase/rules-unit-testing',
);
const {
  doc,
  getDoc,
  setDoc,
  updateDoc,
  deleteDoc,
  deleteField,
  serverTimestamp,
  collection,
  getDocs,
} = require('firebase/firestore');
const fs = require('fs');
const path = require('path');
const assert = require('assert');

const RULES = fs.readFileSync(path.join(__dirname, '../../firestore.rules'), 'utf8');

const USER_A = 'user-a';
const USER_B = 'user-b';
const USER_LEGACY = 'user-legacy';

const registrationPayload = (uid, email, overrides = {}) => ({
  uid,
  name: 'New User',
  email,
  username: '',
  profileImageUrl: '',
  rating: 0,
  ...overrides,
});

const validProfile = (uid, overrides = {}) => ({
  uid,
  name: 'Test User',
  username: 'test_user',
  profileImageUrl: 'https://example.com/a.png',
  bio: 'Hello Roovia',
  updatedAt: new Date('2026-10-01T10:00:00Z'),
  ...overrides,
});

const validHousePublic = (overrides = {}) => ({
  houseId: 'house-1',
  name: 'Sun House',
  city: 'Bartin',
  district: 'Merkez',
  description: 'Near campus',
  rentTotal: 12000,
  electricityTotal: 800,
  waterTotal: 400,
  internetTotal: 500,
  maxMembers: 4,
  memberCount: 2,
  discoverable: true,
  updatedAt: new Date('2026-10-01T10:00:00Z'),
  ...overrides,
});

async function seedData(env) {
  await env.withSecurityRulesDisabled(async (context) => {
    const admin = context.firestore();
    await setDoc(doc(admin, 'user_profiles', USER_A), validProfile(USER_A));
    await setDoc(doc(admin, 'house_public', 'house-1'), validHousePublic());
    await setDoc(doc(admin, 'usernames', 'takenname'), {
      uid: USER_B,
      updatedAt: new Date('2026-10-01T10:00:00Z'),
    });
    // Regression fixtures: existing collections keep working.
    await setDoc(doc(admin, 'users', USER_A), {
      uid: USER_A,
      name: 'Test User',
      email: 'a@example.com',
      username: 'test_user',
      profileImageUrl: '',
      rating: 0,
    });
    // Legacy-shaped document: extra private/server fields must survive
    // unrelated allowed updates and must never become client-mutable.
    await setDoc(doc(admin, 'users', USER_LEGACY), {
      uid: USER_LEGACY,
      name: 'Legacy User',
      email: 'legacy@example.com',
      username: 'legacy_name',
      profileImageUrl: 'http://legacy.example.com/avatar.png',
      rating: 4.5,
      currentHouseId: 'house-1',
      inviteCode: 'OLD01',
      legacyFlag: true,
    });
    await setDoc(doc(admin, 'houses', 'house-1'), {
      houseId: 'house-1',
      name: 'Sun House',
      leaderId: USER_A,
      members: [USER_A],
      inviteCode: 'ABCDE',
      discoverable: true,
    });
  });
}

// Non-aborting denial probe: records PERMITTED vs denied so a vulnerable
// ruleset reports every hole in one run instead of aborting at the first.
const permittedBypasses = [];
let deniedSecurityProbes = 0;
async function expectDenied(label, operation) {
  try {
    await operation;
    permittedBypasses.push(label);
    console.log(`VULNERABLE (permitted): ${label}`);
  } catch (error) {
    deniedSecurityProbes += 1;
    console.log(`denied (safe): ${label}`);
  }
}

const profileDoc = (db, uid) => doc(db, `user_profiles/${uid}`);
const housePublicDoc = (db, hid) => doc(db, `house_public/${hid}`);
const usernameDoc = (db, name) => doc(db, `usernames/${name}`);
const userDoc = (db, uid) => doc(db, `users/${uid}`);

async function adminGet(env, path) {
  let snapshot = null;
  await env.withSecurityRulesDisabled(async (context) => {
    snapshot = await getDoc(doc(context.firestore(), path));
  });
  return snapshot;
}

async function run() {
  const env = await initializeTestEnvironment({
    projectId: 'roovia-rules-test',
    firestore: { rules: RULES, host: '127.0.0.1', port: 8080 },
  });

  try {
    await seedData(env);

    const userA = env.authenticatedContext(USER_A).firestore();
    const userB = env.authenticatedContext(USER_B).firestore();
    const unauth = env.unauthenticatedContext().firestore();

    // ---------- USER PROFILES: reads ----------
    await assertSucceeds(getDoc(profileDoc(userA, USER_A)));
    await assertSucceeds(getDoc(profileDoc(userB, USER_A)));
    await assertSucceeds(getDocs(collection(userA, 'user_profiles')));
    await expectDenied('unauth profile get', getDoc(profileDoc(unauth, USER_A)));
    await expectDenied('unauth profile list', getDocs(collection(unauth, 'user_profiles')));

    // ---------- USER PROFILES: client writes are denied (2D.13G.2) ----------
    // The directory is a trusted backend projection. Well-formed owner writes
    // must fail too: a self write could otherwise publish an impersonating
    // display name or an unverified username.
    const ownerCtx = env.authenticatedContext('user-owner').firestore();
    await expectDenied(
      'owner profile create',
      setDoc(profileDoc(ownerCtx, 'user-owner'), validProfile('user-owner')),
    );
    await expectDenied(
      'owner profile create with sentinel username',
      setDoc(
        profileDoc(ownerCtx, 'user-owner'),
        validProfile('user-owner', { username: '' }),
      ),
    );
    await expectDenied(
      'owner profile update (name)',
      updateDoc(profileDoc(userA, USER_A), { name: 'New Name' }),
    );
    await expectDenied(
      'owner profile update (bio)',
      updateDoc(profileDoc(userA, USER_A), { bio: '' }),
    );
    await expectDenied(
      'owner profile update (username)',
      updateDoc(profileDoc(userA, USER_A), { username: 'now_claimed' }),
    );
    await expectDenied('owner profile delete', deleteDoc(profileDoc(userA, USER_A)));

    // Cross-user attempts remain denied.
    await expectDenied(
      'cross-user profile create',
      setDoc(profileDoc(userB, 'user-cross'), validProfile('user-cross')),
    );
    await expectDenied(
      'cross-user profile update',
      updateDoc(profileDoc(userB, USER_A), { name: 'Hijacked' }),
    );
    await expectDenied(
      'cross-user profile delete',
      deleteDoc(profileDoc(userB, USER_A)),
    );

    // Unauthenticated writes remain denied.
    await expectDenied(
      'unauth profile create',
      setDoc(profileDoc(unauth, 'user-anon'), validProfile('user-anon', { username: '' })),
    );
    await expectDenied(
      'unauth profile update',
      updateDoc(profileDoc(unauth, USER_A), { name: 'Anon' }),
    );
    await expectDenied('unauth profile delete', deleteDoc(profileDoc(unauth, USER_A)));

    // The trusted backend path is unaffected: Admin SDK bypasses rules.
    await env.withSecurityRulesDisabled(async (context) => {
      const adminDb = context.firestore();
      await setDoc(
        doc(adminDb, 'user_profiles', 'user-backend'),
        validProfile('user-backend', { username: '' }),
      );
      await updateDoc(doc(adminDb, 'user_profiles', 'user-backend'), {
        name: 'Backend Updated',
      });
      await deleteDoc(doc(adminDb, 'user_profiles', 'user-backend'));
    });
    console.log('Admin SDK profile writes bypass rules (backend compatible).');

    // Read policy is unchanged after the write lockdown.
    await assertSucceeds(getDoc(profileDoc(userB, USER_A)));
    await assertSucceeds(getDocs(collection(userB, 'user_profiles')));
    await expectDenied('unauth profile get after lockdown', getDoc(profileDoc(unauth, USER_A)));

    // ---------- PRIVATE USERS: reads (2D.13I.2) ----------
    await assertSucceeds(getDoc(userDoc(userA, USER_A)));
    await expectDenied(
      'cross-user private user get',
      getDoc(userDoc(userB, USER_A)),
    );
    await expectDenied(
      'authenticated private user list',
      getDocs(collection(userA, 'users')),
    );
    await expectDenied(
      'unauth private user get',
      getDoc(userDoc(unauth, USER_A)),
    );
    await expectDenied(
      'unauth private user list',
      getDocs(collection(unauth, 'users')),
    );

    // ---------- PRIVATE USERS: registration create ----------
    const registrant = env
      .authenticatedContext('user-register', { email: 'register@example.com' })
      .firestore();
    await assertSucceeds(
      setDoc(
        userDoc(registrant, 'user-register'),
        registrationPayload('user-register', 'register@example.com'),
      ),
    );
    await expectDenied(
      'registration with mismatched uid field',
      setDoc(
        userDoc(registrant, 'user-register-uid'),
        registrationPayload(USER_B, 'register@example.com'),
      ),
    );
    await expectDenied(
      'registration with non-empty username',
      setDoc(
        userDoc(registrant, 'user-register-username'),
        registrationPayload('user-register-username', 'register@example.com', {
          username: 'claimed_name',
        }),
      ),
    );
    await expectDenied(
      'registration with spoofed email',
      setDoc(
        userDoc(registrant, 'user-register-email'),
        registrationPayload('user-register-email', 'victim@example.com'),
      ),
    );
    await expectDenied(
      'registration with non-zero rating',
      setDoc(
        userDoc(registrant, 'user-register-rating'),
        registrationPayload('user-register-rating', 'register@example.com', {
          rating: 5,
        }),
      ),
    );
    await expectDenied(
      'registration with server-owned currentHouseId',
      setDoc(
        userDoc(registrant, 'user-register-house'),
        registrationPayload('user-register-house', 'register@example.com', {
          currentHouseId: 'house-1',
        }),
      ),
    );
    await expectDenied(
      'registration with server-owned fcmToken',
      setDoc(
        userDoc(registrant, 'user-register-token'),
        registrationPayload('user-register-token', 'register@example.com', {
          fcmToken: 'token',
        }),
      ),
    );
    await expectDenied(
      'registration with server-owned avatar path',
      setDoc(
        userDoc(registrant, 'user-register-path'),
        registrationPayload('user-register-path', 'register@example.com', {
          profileImageStoragePath: 'users/user-register-path/profile/avatar.png',
        }),
      ),
    );
    await expectDenied(
      'registration with unknown field',
      setDoc(
        userDoc(registrant, 'user-register-unknown'),
        registrationPayload('user-register-unknown', 'register@example.com', {
          admin: true,
        }),
      ),
    );
    await expectDenied(
      'cross-user registration create',
      setDoc(
        userDoc(userB, 'user-register-cross'),
        registrationPayload('user-register-cross', 'register@example.com'),
      ),
    );
    await expectDenied(
      'registration with malformed name',
      setDoc(
        userDoc(registrant, 'user-register-name-type'),
        registrationPayload('user-register-name-type', 'register@example.com', {
          name: 42,
        }),
      ),
    );

    // ---------- PRIVATE USERS: allowed owner updates ----------
    await assertSucceeds(updateDoc(userDoc(userA, USER_A), { name: 'Owner Rename' }));
    await assertSucceeds(
      updateDoc(userDoc(userA, USER_A), {
        profileImageUrl: 'https://example.com/avatar.png',
        profileImageStoragePath: `users/${USER_A}/profile/avatar_1.png`,
        profileImageUpdatedAt: serverTimestamp(),
      }),
    );
    await assertSucceeds(
      updateDoc(userDoc(userA, USER_A), {
        profileImageUrl: '',
        profileImageStoragePath: deleteField(),
        profileImageUpdatedAt: serverTimestamp(),
      }),
    );
    await assertSucceeds(
      updateDoc(userDoc(userA, USER_A), {
        fcmToken: 'fcm-token-value',
        fcmTokenUpdatedAt: serverTimestamp(),
      }),
    );
    await assertSucceeds(
      updateDoc(userDoc(userA, USER_A), {
        name: 'Owner Rename Two',
        profileImageUrl: 'https://example.com/avatar-2.png',
      }),
    );

    // ---------- PRIVATE USERS: denied owner updates ----------
    for (const [label, patch] of [
      ['username mutation', { username: 'stolen_name' }],
      ['uid mutation', { uid: USER_B }],
      ['email mutation', { email: 'spoofed@example.com' }],
      ['rating mutation', { rating: 5 }],
      ['currentHouseId mutation', { currentHouseId: 'house-1' }],
      ['unknown field insertion', { isAdmin: true }],
      ['name deletion', { name: deleteField() }],
      ['email deletion', { email: deleteField() }],
      ['username deletion', { username: deleteField() }],
      ['rating deletion', { rating: deleteField() }],
      ['fcmToken deletion', { fcmToken: deleteField() }],
      ['profileImageUrl deletion', { profileImageUrl: deleteField() }],
    ]) {
      await expectDenied(
        `private user ${label}`,
        updateDoc(userDoc(userA, USER_A), patch),
      );
    }

    for (const [label, patch] of [
      ['empty name', { name: '' }],
      ['non-string name', { name: 42 }],
      ['overlong name', { name: 'a'.repeat(201) }],
      ['non-string avatar url', { profileImageUrl: 42 }],
      ['overlong avatar url', { profileImageUrl: 'https://example.com/' + 'a'.repeat(2048) }],
      ['empty fcm token', { fcmToken: '' }],
      ['non-string fcm token', { fcmToken: 42 }],
      [
        'foreign avatar path',
        { profileImageStoragePath: `users/${USER_B}/profile/avatar.png` },
      ],
      [
        'malformed avatar path',
        { profileImageStoragePath: 'profile_images/elsewhere/avatar.png' },
      ],
      ['forged avatar timestamp', { profileImageUpdatedAt: new Date('2020-01-01T00:00:00Z') }],
      ['forged fcm timestamp', { fcmTokenUpdatedAt: new Date('2020-01-01T00:00:00Z') }],
    ]) {
      await expectDenied(
        `private user ${label}`,
        updateDoc(userDoc(userA, USER_A), patch),
      );
    }

    await expectDenied(
      'cross-user private user update',
      updateDoc(userDoc(userB, USER_A), { name: 'Hijacked' }),
    );
    await expectDenied(
      'unauth private user update',
      updateDoc(userDoc(unauth, USER_A), { name: 'Anon' }),
    );

    // ---------- PRIVATE USERS: deletion denied ----------
    await expectDenied('owner private user delete', deleteDoc(userDoc(userA, USER_A)));
    await expectDenied(
      'cross-user private user delete',
      deleteDoc(userDoc(userB, USER_A)),
    );
    await expectDenied(
      'unauth private user delete',
      deleteDoc(userDoc(unauth, USER_A)),
    );

    // ---------- PRIVATE USERS: legacy compatibility ----------
    const legacyUser = env.authenticatedContext(USER_LEGACY).firestore();
    const legacyDoc = userDoc(legacyUser, USER_LEGACY);
    await assertSucceeds(updateDoc(legacyDoc, { name: 'Legacy Rename' }));
    const legacyAfter = await adminGet(env, `users/${USER_LEGACY}`);
    assert.strictEqual(legacyAfter.data().legacyFlag, true);
    assert.strictEqual(legacyAfter.data().currentHouseId, 'house-1');
    assert.strictEqual(legacyAfter.data().rating, 4.5);
    assert.strictEqual(legacyAfter.data().name, 'Legacy Rename');
    await expectDenied(
      'legacy private user cannot mutate currentHouseId',
      updateDoc(legacyDoc, { currentHouseId: 'house-2' }),
    );

    // Admin SDK operations remain compatible.
    await env.withSecurityRulesDisabled(async (context) => {
      const adminDb = context.firestore();
      await setDoc(doc(adminDb, 'users', 'user-admin'), {
        uid: 'user-admin',
        name: 'Admin Managed',
        username: 'admin_name',
      });
      await updateDoc(doc(adminDb, 'users', 'user-admin'), {
        username: 'admin_renamed',
      });
      await updateDoc(doc(adminDb, 'users', USER_A), { fcmToken: deleteField() });
      await deleteDoc(doc(adminDb, 'users', 'user-admin'));
    });
    console.log('Admin SDK private user writes bypass rules (backend compatible).');

    // ---------- HOUSE PUBLIC: reads ----------
    await assertSucceeds(getDoc(housePublicDoc(userA, 'house-1')));
    await assertSucceeds(getDocs(collection(userA, 'house_public')));
    await expectDenied('unauth house_public get', getDoc(housePublicDoc(unauth, 'house-1')));
    await expectDenied('unauth house_public list', getDocs(collection(unauth, 'house_public')));

    // ---------- HOUSE PUBLIC: client writes denied ----------
    await expectDenied(
      'house_public client create (valid shape)',
      setDoc(housePublicDoc(userA, 'house-new'), validHousePublic({ houseId: 'house-new' })),
    );
    await expectDenied(
      'house_public client update',
      updateDoc(housePublicDoc(userA, 'house-1'), { name: 'Edited' }),
    );
    await expectDenied('house_public client delete', deleteDoc(housePublicDoc(userA, 'house-1')));

    // Sensitive / invalid shapes are rejected (writes denied regardless;
    // backend sync must enforce the allowlist when it lands).
    const sensitiveHouses = {
      address: 'Exact street 12',
      inviteCode: 'ABCDE',
      members: [USER_A],
      leaderId: USER_A,
      secretSetting: true,
    };
    for (const [key, value] of Object.entries(sensitiveHouses)) {
      await expectDenied(
        `house_public create with forbidden field ${key}`,
        setDoc(housePublicDoc(userA, `house-${key}`), validHousePublic({ houseId: `house-${key}`, [key]: value })),
      );
    }
    await expectDenied(
      'house_public create with unknown field',
      setDoc(housePublicDoc(userA, 'house-unknown'), validHousePublic({ houseId: 'house-unknown', foo: 'bar' })),
    );
    await expectDenied(
      'house_public create with wrong type',
      setDoc(
        housePublicDoc(userA, 'house-badtype'),
        validHousePublic({ houseId: 'house-badtype', memberCount: 'two' }),
      ),
    );

    // ---------- USERNAMES: reads / denied writes ----------
    await assertSucceeds(getDoc(usernameDoc(userA, 'takenname')));
    await expectDenied('unauth username get', getDoc(usernameDoc(unauth, 'takenname')));
    await expectDenied('unauth username claim', setDoc(usernameDoc(unauth, 'squat1'), { uid: 'anon' }));
    await expectDenied(
      'standalone username squat',
      setDoc(usernameDoc(userA, 'squat-by-a'), { uid: USER_A, updatedAt: new Date() }),
    );
    await expectDenied(
      'cross-user username claim',
      setDoc(usernameDoc(userA, 'evil-claim'), { uid: USER_B, updatedAt: new Date() }),
    );
    await expectDenied(
      'duplicate username claim',
      setDoc(usernameDoc(userA, 'takenname'), { uid: USER_A, updatedAt: new Date() }),
    );
    await expectDenied(
      'username update',
      updateDoc(usernameDoc(userB, 'takenname'), { uid: USER_A }),
    );
    await expectDenied('username delete', deleteDoc(usernameDoc(userB, 'takenname')));

    // ---------- REGRESSION: other collections unchanged ----------
    await assertSucceeds(getDoc(doc(userA, 'houses', 'house-1')));
    await assertSucceeds(getDoc(doc(userB, 'houses', 'house-1')));
    await expectDenied('unauth houses read', getDoc(doc(unauth, 'houses', 'house-1')));

    if (permittedBypasses.length > 0) {
      console.log(
        `\nSECURITY HOLES OPEN (${permittedBypasses.length}):\n- ${permittedBypasses.join('\n- ')}`,
      );
    } else {
      console.log('All public-data authorization attacks denied.');
    }
    console.log(`Denied security probes: ${deniedSecurityProbes}`);
    assert.strictEqual(
      permittedBypasses.length,
      0,
      `Public-data bypasses permitted: ${permittedBypasses.join('; ')}`,
    );

    console.log('All privacy rules tests passed.');
  } finally {
    await env.cleanup();
  }
}

run().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
