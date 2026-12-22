import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  deleteDoc,
  doc,
  getDoc,
  serverTimestamp,
  setDoc,
  updateDoc,
} from 'firebase/firestore';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const rulesPath = path.resolve(__dirname, '..', '..', 'firestore.rules');
const rules = fs.readFileSync(rulesPath, 'utf8');

const projectId = 'hoppy-english';
const testEnv = await initializeTestEnvironment({
  projectId,
  firestore: {
    rules,
    host: '127.0.0.1',
    port: 8080,
  },
});

let passed = 0;
async function check(name, fn) {
  await fn();
  passed += 1;
  console.log(`PASS: ${name}`);
}

try {
  await testEnv.clearFirestore();

  const alice = testEnv.authenticatedContext('alice').firestore();
  const bob = testEnv.authenticatedContext('bob').firestore();
  const anon = testEnv.unauthenticatedContext().firestore();

  const validDoc = {
    payload: JSON.stringify({ schema: 1, children: ['أحمد'] }),
    schemaVersion: 1,
    updatedAt: serverTimestamp(),
  };

  await check('unauthenticated cannot read or write parent_backups', async () => {
    await assertFails(setDoc(doc(anon, 'parent_backups', 'alice'), validDoc));
    await assertFails(getDoc(doc(anon, 'parent_backups', 'alice')));
  });

  await check('owner can create, read, and update valid backup', async () => {
    await assertSucceeds(setDoc(doc(alice, 'parent_backups', 'alice'), validDoc));
    const snap = await assertSucceeds(getDoc(doc(alice, 'parent_backups', 'alice')));
    assert.equal(snap.exists(), true);
    await assertSucceeds(
      updateDoc(doc(alice, 'parent_backups', 'alice'), {
        payload: JSON.stringify({ schema: 1, children: ['أحمد', 'ليلى'] }),
        schemaVersion: 2,
        updatedAt: serverTimestamp(),
      }),
    );
  });

  await check('other authenticated user cannot read, overwrite, or delete owner backup', async () => {
    await assertFails(getDoc(doc(bob, 'parent_backups', 'alice')));
    await assertFails(setDoc(doc(bob, 'parent_backups', 'alice'), validDoc));
    await assertFails(deleteDoc(doc(bob, 'parent_backups', 'alice')));
  });

  await check('rejects unexpected extra fields', async () => {
    await assertFails(
      setDoc(doc(alice, 'parent_backups', 'alice'), {
        ...validDoc,
        extra: 'blocked',
      }),
    );
  });

  await check('rejects empty payload', async () => {
    await assertFails(
      setDoc(doc(alice, 'parent_backups', 'alice'), {
        ...validDoc,
        payload: '',
      }),
    );
  });

  await check('rejects non-string payload', async () => {
    await assertFails(
      setDoc(doc(alice, 'parent_backups', 'alice'), {
        ...validDoc,
        payload: 12345,
      }),
    );
  });

  await check('rejects oversized payload (> 950000 bytes)', async () => {
    await assertFails(
      setDoc(doc(alice, 'parent_backups', 'alice'), {
        ...validDoc,
        payload: 'a'.repeat(950001),
      }),
    );
  });

  await check('accepts payload at exact boundary (950000 bytes)', async () => {
    await assertSucceeds(
      setDoc(doc(alice, 'parent_backups', 'alice'), {
        ...validDoc,
        payload: 'a'.repeat(950000),
      }),
    );
  });

  await check('rejects invalid schemaVersion (0 or string)', async () => {
    await assertFails(
      setDoc(doc(alice, 'parent_backups', 'alice'), {
        ...validDoc,
        schemaVersion: 0,
      }),
    );
    await assertFails(
      setDoc(doc(alice, 'parent_backups', 'alice'), {
        ...validDoc,
        schemaVersion: '1',
      }),
    );
  });

  await check('default deny blocks all other collections', async () => {
    await assertFails(setDoc(doc(alice, 'users', 'alice'), { name: 'x' }));
    await assertFails(getDoc(doc(alice, 'users', 'alice')));
    await assertFails(setDoc(doc(alice, 'child_audio', 'alice'), { data: 'nope' }));
  });

  await check('owner can delete own backup', async () => {
    await assertSucceeds(deleteDoc(doc(alice, 'parent_backups', 'alice')));
  });

  console.log(`\nALL ${passed} FIRESTORE RULES EMULATOR CHECKS PASSED.`);
} finally {
  await testEnv.cleanup();
}
