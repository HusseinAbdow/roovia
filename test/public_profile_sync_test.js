// Phase 2D.13G.1 trusted public-profile sync tests (backend, NOT deployed).
//
// Exercises the ACTUAL projection handler in functions/publicProfile.js
// against the Firestore emulator through the Admin SDK (which is what the
// syncUserPublicProfile trigger in functions/index.js invokes). The handler
// reads CURRENT committed state inside a transaction and ignores event
// payloads, so ordering cases are driven with real document lifecycles:
// stale/redelivered triggers are plain re-invocations after the truth has
// moved on. The final sections verify compatibility with the username
// Callable transactions and transactional failure recovery.
//
// Security gate: clients can still write user_profiles directly, so this
// trigger is emulator-only until those rules are restricted (2D.13G).
//
// Run with the Firestore emulator:
//   cd functions && npx firebase-tools emulators:exec --only firestore \
//     --project roovia-profile-sync-test "node ../test/public_profile_sync_test.js"
//
const admin = require('firebase-admin');
const assert = require('assert');

const {
  PUBLIC_PROFILE_KEYS,
  handleUserWrite,
} = require('../functions/publicProfile');
const usernameService = require('../functions/usernames');

if (admin.apps.length === 0) {
  admin.initializeApp({ projectId: 'roovia-profile-sync-test' });
}
const db = admin.firestore();
const { FieldValue } = admin.firestore;

const PRIVATE_KEYS = [
  'email',
  'fcmToken',
  'fcmTokenUpdatedAt',
  'profileImageStoragePath',
  'profileImageUpdatedAt',
  'currentHouseId',
  'rating',
  'inviteCode',
  'memberships',
  'phone',
];

const EXPECTED_KEYS = [...PUBLIC_PROFILE_KEYS].sort();

async function seedUser(uid, data) {
  await db.collection('users').doc(uid).set({ uid, ...data });
}

async function updateUser(uid, data) {
  await db.collection('users').doc(uid).update(data);
}

async function reserve(username, uid) {
  await db.collection('usernames').doc(username).set({
    uid,
    createdAt: FieldValue.serverTimestamp(),
  });
}

async function readProfile(uid) {
  const snap = await db.collection('user_profiles').doc(uid).get();
  return snap.exists === true ? snap.data() : null;
}

function assertProfileShape(label, profile) {
  assert.ok(profile, `${label}: profile must exist`);
  assert.deepStrictEqual(
    Object.keys(profile).sort(),
    EXPECTED_KEYS,
    `${label}: profile must contain exactly the public allowlist`,
  );
  for (const key of PRIVATE_KEYS) {
    assert.ok(
      !Object.prototype.hasOwnProperty.call(profile, key),
      `${label}: private field ${key} leaked into the public profile`,
    );
  }
  assert.ok(
    typeof profile.updatedAt === 'object' && typeof profile.updatedAt.toMillis === 'function',
    `${label}: updatedAt must be a timestamp`,
  );
  assert.strictEqual(typeof profile.uid, 'string', `${label}: uid must be present`);
}

async function enableGate() {
  await db.doc(usernameService.GATE_DOC_PATH).set({ enabled: true });
}

async function disableGate() {
  await db.doc(usernameService.GATE_DOC_PATH).delete();
}

// Wraps the real client so the first transaction attempt fails, proving the
// handler holds no partial state and a later invocation can recover.
function failingDb(realDb, failures = 1) {
  let remaining = failures;
  return {
    collection: (name) => realDb.collection(name),
    runTransaction: (fn) => {
      if (remaining > 0) {
        remaining -= 1;
        return Promise.reject(new Error('injected transaction failure'));
      }
      return realDb.runTransaction(fn);
    },
  };
}

async function run() {
  // 1. Registration creates the expected public-profile schema.
  {
    const uid = 'pp-register';
    await seedUser(uid, {
      name: 'Amina',
      username: '',
      profileImageUrl: '',
      email: 'amina@example.com',
      fcmToken: 'secret-token',
    });
    const result = await handleUserWrite(db, uid);
    const profile = await readProfile(uid);
    assert.strictEqual(result.status, 'created');
    assertProfileShape('registration', profile);
    assert.strictEqual(profile.name, 'Amina');
    assert.strictEqual(profile.username, '');
    assert.strictEqual(profile.profileImageUrl, '');
    assert.strictEqual(profile.bio, '');
    console.log('ok 1: registration schema');
  }

  // 2. Display-name changes propagate.
  {
    const uid = 'pp-name';
    await seedUser(uid, { name: 'First Name', username: '', profileImageUrl: '' });
    await handleUserWrite(db, uid);
    await updateUser(uid, { name: 'Second Name' });
    const result = await handleUserWrite(db, uid);
    const profile = await readProfile(uid);
    assert.strictEqual(result.status, 'updated');
    assert.strictEqual(profile.name, 'Second Name');
    console.log('ok 2: display-name propagation');
  }

  // 3. Avatar updates propagate.
  {
    const uid = 'pp-avatar';
    await seedUser(uid, { name: 'Avatar User', username: '', profileImageUrl: '' });
    await handleUserWrite(db, uid);
    await updateUser(uid, { profileImageUrl: 'https://cdn.example/a.jpg' });
    const result = await handleUserWrite(db, uid);
    const profile = await readProfile(uid);
    assert.strictEqual(result.status, 'updated');
    assert.strictEqual(profile.profileImageUrl, 'https://cdn.example/a.jpg');
    console.log('ok 3: avatar propagation');
  }

  // 4. Missing name uses the safe display-name fallback.
  {
    const uid = 'pp-noname';
    await seedUser(uid, { username: '', profileImageUrl: '', email: 'x@example.com' });
    await handleUserWrite(db, uid);
    assert.strictEqual((await readProfile(uid)).name, 'Member');

    const blankUid = 'pp-blankname';
    await seedUser(blankUid, { name: '   ', username: '', profileImageUrl: '' });
    await handleUserWrite(db, blankUid);
    assert.strictEqual((await readProfile(blankUid)).name, 'Member');
    console.log('ok 4: display-name fallback');
  }

  // 5. Oversized/invalid public fields are safely normalized.
  {
    const uid = 'pp-normalize';
    await seedUser(uid, {
      name: 'n'.repeat(120),
      username: 12345,
      profileImageUrl: 'u'.repeat(3000),
    });
    await handleUserWrite(db, uid);
    const profile = await readProfile(uid);
    assert.strictEqual(profile.name.length, 80);
    assert.strictEqual(profile.username, '');
    assert.strictEqual(profile.profileImageUrl, '');
    assertProfileShape('normalization', profile);

    await db.collection('user_profiles').doc(uid).update({ bio: 'b'.repeat(600) });
    await handleUserWrite(db, uid);
    assert.strictEqual((await readProfile(uid)).bio.length, 500);

    const numericNameUid = 'pp-numeric-name';
    await seedUser(numericNameUid, { name: 42, username: '', profileImageUrl: 7 });
    await handleUserWrite(db, numericNameUid);
    const numericProfile = await readProfile(numericNameUid);
    assert.strictEqual(numericProfile.name, 'Member');
    assert.strictEqual(numericProfile.profileImageUrl, '');
    console.log('ok 5: field normalization');
  }

  // 6. A valid-looking unreserved username publishes the sentinel.
  {
    const uid = 'pp-unreserved';
    await seedUser(uid, { name: 'Unreserved', username: 'ghost_name', profileImageUrl: '' });
    const result = await handleUserWrite(db, uid);
    const profile = await readProfile(uid);
    assert.strictEqual(result.status, 'created');
    assert.strictEqual(profile.username, '');
    console.log('ok 6: unreserved username publishes sentinel');
  }

  // 7. A reservation owned by another account publishes the sentinel.
  {
    const uid = 'pp-foreign';
    await reserve('taken_name', 'pp-someone-else');
    await seedUser(uid, { name: 'Foreign', username: 'taken_name', profileImageUrl: '' });
    await handleUserWrite(db, uid);
    assert.strictEqual((await readProfile(uid)).username, '');
    console.log('ok 7: foreign reservation publishes sentinel');
  }

  // 8. A matching reservation publishes the verified username.
  {
    const uid = 'pp-verified';
    await reserve('owner_name', uid);
    await seedUser(uid, {
      name: 'Verified',
      username: '  Owner_Name  ',
      profileImageUrl: '',
    });
    const result = await handleUserWrite(db, uid);
    assert.strictEqual(result.status, 'created');
    assert.strictEqual((await readProfile(uid)).username, 'owner_name');
    console.log('ok 8: matching reservation publishes verified username');
  }

  // 9. A legacy mirrored username without a reservation is demoted.
  {
    const uid = 'pp-legacy';
    await seedUser(uid, { name: 'Legacy', username: 'legacy_ok', profileImageUrl: '' });
    await db.collection('user_profiles').doc(uid).set({
      uid,
      name: 'Legacy',
      username: 'legacy_ok',
      profileImageUrl: '',
      bio: '',
      updatedAt: FieldValue.serverTimestamp(),
    });
    const result = await handleUserWrite(db, uid);
    const profile = await readProfile(uid);
    assert.strictEqual(result.status, 'updated');
    assert.strictEqual(profile.username, '');
    console.log('ok 9: legacy unreserved username demoted to sentinel');
  }

  // 10. An existing public bio is preserved across projections.
  {
    const uid = 'pp-bio';
    await seedUser(uid, { name: 'Bio Owner', username: '', profileImageUrl: '' });
    await handleUserWrite(db, uid);
    await db.collection('user_profiles').doc(uid).update({ bio: 'Quiet neighbor. Loves tea.' });
    await updateUser(uid, { name: 'Bio Owner Renamed' });
    const result = await handleUserWrite(db, uid);
    const profile = await readProfile(uid);
    assert.strictEqual(result.status, 'updated');
    assert.strictEqual(profile.bio, 'Quiet neighbor. Loves tea.');
    assert.strictEqual(profile.name, 'Bio Owner Renamed');
    console.log('ok 10: bio preservation');
  }

  // 11. Private fields never appear.
  {
    const uid = 'pp-private';
    await seedUser(uid, {
      name: 'Private User',
      username: '',
      profileImageUrl: '',
      email: 'private@example.com',
      phone: '+900000000',
      fcmToken: 'token-abc',
      profileImageStoragePath: 'avatars/pp-private.jpg',
      currentHouseId: 'house-secret',
      rating: { score: 4.9, count: 12 },
      inviteCode: 'INVITE123',
      memberships: { 'house-secret': 'admin' },
    });
    await handleUserWrite(db, uid);
    const profile = await readProfile(uid);
    assertProfileShape('private-fields', profile);
    const serialized = JSON.stringify(profile);
    for (const privateValue of [
      'private@example.com',
      '+900000000',
      'token-abc',
      'avatars/pp-private.jpg',
      'house-secret',
      'INVITE123',
    ]) {
      assert.ok(!serialized.includes(privateValue), `private value leaked: ${privateValue}`);
    }
    console.log('ok 11: private fields excluded');
  }

  // 12. Repeated invocation is idempotent (no write, updatedAt stable).
  {
    const uid = 'pp-idempotent';
    await seedUser(uid, { name: 'Stable', username: '', profileImageUrl: '' });
    const first = await handleUserWrite(db, uid);
    const before = await readProfile(uid);
    const second = await handleUserWrite(db, uid);
    const third = await handleUserWrite(db, uid);
    const after = await readProfile(uid);
    assert.strictEqual(first.status, 'created');
    assert.strictEqual(second.status, 'unchanged');
    assert.strictEqual(third.status, 'unchanged');
    assert.strictEqual(after.updatedAt.toMillis(), before.updatedAt.toMillis());
    for (const key of ['uid', 'name', 'username', 'profileImageUrl', 'bio']) {
      assert.strictEqual(after[key], before[key], `idempotency: ${key} changed`);
    }
    console.log('ok 12: idempotent repeated invocation');
  }

  // 13. Out-of-order/stale invocation converges to current state.
  {
    const uid = 'pp-ordering';
    await seedUser(uid, { name: 'Version One', username: '', profileImageUrl: '' });
    await handleUserWrite(db, uid);
    await updateUser(uid, { name: 'Version Two' });
    await handleUserWrite(db, uid);
    await updateUser(uid, { name: 'Version Three' });
    // A redelivered event from an older version would invoke the same
    // payload-free handler; it must project the latest committed truth.
    const stale = await handleUserWrite(db, uid);
    const profile = await readProfile(uid);
    assert.strictEqual(stale.status, 'updated');
    assert.strictEqual(profile.name, 'Version Three');
    const replay = await handleUserWrite(db, uid);
    assert.strictEqual(replay.status, 'unchanged');
    console.log('ok 13: out-of-order convergence');
  }

  // 14. A deleted private user leaves the public profile intact (fail closed).
  {
    const uid = 'pp-deleted';
    await seedUser(uid, { name: 'Gone Soon', username: '', profileImageUrl: '' });
    await handleUserWrite(db, uid);
    const before = await readProfile(uid);
    await db.collection('users').doc(uid).delete();
    const result = await handleUserWrite(db, uid);
    const after = await readProfile(uid);
    assert.strictEqual(result.status, 'skipped-missing-user');
    for (const key of ['uid', 'name', 'username', 'profileImageUrl', 'bio']) {
      assert.strictEqual(after[key], before[key], `delete handling: ${key} changed`);
    }
    assert.strictEqual(after.updatedAt.toMillis(), before.updatedAt.toMillis());
    console.log('ok 14: missing private user fails closed');
  }

  // 15. The username Callable mirror and the trigger remain compatible.
  {
    const uid = 'pp-callable';
    await enableGate();
    try {
      await seedUser(uid, { name: 'Caller', username: '', profileImageUrl: '' });
      await handleUserWrite(db, uid);

      const first = await usernameService.claimUsername(db, uid, 'caller_name');
      assert.strictEqual(first.status, 'claimed');
      assert.strictEqual((await readProfile(uid)).username, 'caller_name');

      const afterClaim = await handleUserWrite(db, uid);
      assert.strictEqual(afterClaim.status, 'unchanged');
      assert.strictEqual((await readProfile(uid)).username, 'caller_name');

      // An untrusted self-write to users.username cannot publish anything.
      await updateUser(uid, { username: 'hijack_name' });
      const afterTamper = await handleUserWrite(db, uid);
      assert.strictEqual(afterTamper.status, 'updated');
      assert.strictEqual((await readProfile(uid)).username, '');

      // Rename through the Callable restores a verified value; retrieval of
      // state stays compatible even though the trigger may run afterwards.
      const second = await usernameService.changeUsername(db, uid, 'caller_next');
      assert.strictEqual(second.status, 'claimed');
      assert.strictEqual((await readProfile(uid)).username, 'caller_next');
      const afterRename = await handleUserWrite(db, uid);
      assert.strictEqual(afterRename.status, 'unchanged');
      assert.strictEqual((await readProfile(uid)).username, 'caller_next');
      assert.strictEqual((await readProfile(uid)).name, 'Caller');
    } finally {
      await disableGate();
    }
    console.log('ok 15: username Callable compatibility');
  }

  // 16. A failed transaction leaves no partial state; a later invocation
  //     recovers to the correct projection.
  {
    const uid = 'pp-retry';
    await seedUser(uid, { name: 'Retry User', username: '', profileImageUrl: '' });
    const flaky = failingDb(db, 1);
    await assert.rejects(
      () => handleUserWrite(flaky, uid),
      /injected transaction failure/,
      'transaction failure must propagate',
    );
    assert.strictEqual(await readProfile(uid), null, 'no partial profile may be written');

    const recovered = await handleUserWrite(db, uid);
    const profile = await readProfile(uid);
    assert.strictEqual(recovered.status, 'created');
    assertProfileShape('retry', profile);
    assert.strictEqual(profile.name, 'Retry User');
    console.log('ok 16: transaction failure recovery');
  }

  console.log('All public profile sync tests passed.');
}

run().catch((error) => {
  console.error('Public profile sync tests failed:', error);
  process.exitCode = 1;
});
