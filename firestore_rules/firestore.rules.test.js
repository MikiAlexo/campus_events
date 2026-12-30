const fs = require('fs');
const path = require('path');
const {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} = require('@firebase/rules-unit-testing');
const {
  doc,
  getDoc,
  setDoc,
  updateDoc,
  deleteDoc,
  Timestamp,
} = require('firebase/firestore');

const PROJECT_ID = 'campus-events-rules-test';

function validEvent(organizerId, id = 'event-1') {
  return {
    id,
    title: 'Flutter Workshop',
    description: 'Hands-on session',
    category: 'tech',
    startDateTime: Timestamp.fromDate(new Date('2026-12-05T09:00:00Z')),
    endDateTime: Timestamp.fromDate(new Date('2026-12-05T12:00:00Z')),
    agenda: '09:00 Intro',
    speakerName: 'Meron Tadesse',
    speakerBio: 'Senior Flutter dev',
    imageUrl: 'https://example.com/img.png',
    participantLimit: 60,
    organizerId,
    clubId: 'club-1',
    venueId: 'venue-2',
  };
}

function validUser(uid, role = 'student') {
  return {
    id: uid,
    fullName: 'Abebe Kebede',
    email: `${uid}@university.edu`,
    programme: 'Computer Science',
    role,
    createdAt: Timestamp.fromDate(new Date('2026-09-01T00:00:00Z')),
  };
}

async function run() {
  const rules = fs.readFileSync(
    path.join(__dirname, '..', 'firestore.rules'),
    'utf8',
  );

  const testEnv = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: { rules },
  });

  try {
    const anonDb = testEnv.unauthenticatedContext().firestore();
    const aliceDb = testEnv.authenticatedContext('alice').firestore();
    const bobDb = testEnv.authenticatedContext('bob').firestore();

    // Seed data with rules disabled.
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      const db = ctx.firestore();
      await setDoc(doc(db, 'users', 'alice'), validUser('alice'));
      await setDoc(doc(db, 'events', 'event-1'), validEvent('alice'));
      await setDoc(doc(db, 'clubs', 'club-1'), {
        id: 'club-1',
        name: 'Tech Club',
        description: 'Student tech society',
        organizerId: 'alice',
      });
    });

    // users/{userId}
    await assertSucceeds(getDoc(doc(aliceDb, 'users', 'alice')));
    await assertFails(getDoc(doc(bobDb, 'users', 'alice')));
    await assertFails(getDoc(doc(anonDb, 'users', 'alice')));
    await assertSucceeds(setDoc(doc(bobDb, 'users', 'bob'), validUser('bob')));
    await assertFails(
      updateDoc(doc(aliceDb, 'users', 'alice'), { email: 'hacked@evil.com' }),
    );
    await assertFails(deleteDoc(doc(aliceDb, 'users', 'alice')));

    // events/{eventId}
    await assertSucceeds(getDoc(doc(anonDb, 'events', 'event-1')));
    await assertFails(
      setDoc(doc(anonDb, 'events', 'event-2'), validEvent('alice', 'event-2')),
    );
    await assertFails(
      setDoc(doc(bobDb, 'events', 'event-2'), validEvent('alice', 'event-2')),
    );
    await assertSucceeds(
      setDoc(doc(bobDb, 'events', 'event-2'), validEvent('bob', 'event-2')),
    );
    await assertFails(
      updateDoc(doc(bobDb, 'events', 'event-1'), { title: 'Hijacked' }),
    );
    await assertSucceeds(
      updateDoc(doc(aliceDb, 'events', 'event-1'), { title: 'Updated Title' }),
    );
    await assertFails(deleteDoc(doc(bobDb, 'events', 'event-1')));
    await assertSucceeds(deleteDoc(doc(aliceDb, 'events', 'event-1')));

    // clubs/{clubId}
    await assertSucceeds(getDoc(doc(anonDb, 'clubs', 'club-1')));
    await assertFails(
      updateDoc(doc(bobDb, 'clubs', 'club-1'), { name: 'Hijacked Club' }),
    );
    await assertSucceeds(
      updateDoc(doc(aliceDb, 'clubs', 'club-1'), { name: 'Renamed Club' }),
    );

    // Default deny
    await assertFails(getDoc(doc(aliceDb, 'secrets', 'doc-1')));
    await assertFails(setDoc(doc(aliceDb, 'secrets', 'doc-1'), { a: 1 }));

    console.log('All Firestore security rule tests passed.');
  } finally {
    await testEnv.cleanup();
  }
}

run().catch((err) => {
  console.error(err);
  process.exit(1);
});
