// Multiplayer relay test: real WebSocket clients, real server.
// Verifies join, position sync, chat, roster events, and the fast-travel
// teleport case (must keep syncing after a flight-pad jump).

import WebSocket from 'ws';

const URL = process.env.MP_URL || 'ws://localhost:8080';
const wait = (ms) => new Promise((r) => setTimeout(r, ms));
let failures = 0;
const check = (n, c, x = '') => { console.log(`${c ? '  PASS' : '  FAIL'}  ${n} ${x}`); if (!c) failures++; };

function client(name) {
  const ws = new WebSocket(URL);
  const inbox = [];
  ws.on('open', () => ws.send(JSON.stringify({ type: 'join', room: 'qa-room', name })));
  ws.on('message', (d) => inbox.push(JSON.parse(d.toString())));
  return new Promise((resolve) => {
    ws.on('message', (d) => {
      if (JSON.parse(d.toString()).type === 'welcome') resolve({ ws, inbox, name });
    });
  });
}
const pos = (x, z) => ({ type: 'pos', pos: { x, y: 0, z }, heading: 0, inVehicle: false });

const alice = await client('Alice');
const bob = await client('Bob');
await wait(300);
check('both clients got welcome', alice.inbox.some((m) => m.type === 'welcome') && bob.inbox.some((m) => m.type === 'welcome'));
// Bob's welcome roster should already list Alice (she joined first)
check('welcome includes existing players', bob.inbox.find((m) => m.type === 'welcome').players.some((p) => p.name === 'Alice'));

// normal position relay
alice.ws.send(JSON.stringify(pos(10, 20)));
await wait(200);
check('position relayed to other client', bob.inbox.some((m) => m.type === 'pos' && m.name === 'Alice' && m.pos.x === 10));

// chat relay
alice.ws.send(JSON.stringify({ type: 'chat', text: 'hello from QA' }));
await wait(200);
check('chat relayed', bob.inbox.some((m) => m.type === 'chat' && m.text === 'hello from QA'));

// ---- the regression: fast-travel teleport must not silence the player ----
bob.ws.send(JSON.stringify(pos(10, 20)));          // establish anchor
await wait(120);
bob.ws.send(JSON.stringify(pos(1200, 800)));       // flight pad: huge jump
await wait(120);
bob.ws.send(JSON.stringify(pos(1205, 805)));       // normal move afterwards
await wait(300);
const bobsSeen = alice.inbox.filter((m) => m.type === 'pos' && m.name === 'Bob');
check('player keeps syncing after fast travel', bobsSeen.some((m) => m.pos.x === 1205), `(saw ${bobsSeen.length} packets)`);
check('jump packet itself was dropped, not relayed', !alice.inbox.some((m) => m.type === 'pos' && m.name === 'Bob' && m.pos.x === 1200));

// spam rejection (rate limit is 30 msg/s)
for (let i = 0; i < 60; i++) bob.ws.send(JSON.stringify({ type: 'chat', text: 'spam ' + i }));
await wait(300);
const spamCount = alice.inbox.filter((m) => m.type === 'chat' && m.text.startsWith('spam')).length;
check('rate limiting drops excess messages', spamCount < 45, `(relayed ${spamCount}/60)`);

// crew invite relay
const aliceId = alice.inbox.find((m) => m.type === 'welcome').id;
const bobId = bob.inbox.find((m) => m.type === 'welcome').id;
alice.ws.send(JSON.stringify({ type: 'invite', targetId: bobId }));
await wait(200);
check('crew invite delivered', bob.inbox.some((m) => m.type === 'invite' && m.fromId === aliceId));

// ---- cross-world co-op mission (real server-side logic) ----
console.log('\n[co-op]');
const coopOf = (c) => c.inbox.filter((m) => m.type === 'coop_state').at(-1);
alice.ws.send(JSON.stringify({ type: 'coop_start', world: 'west' }));   // Alice in West
await wait(200);
check('coop started and broadcast', !!coopOf(bob), '');
bob.ws.send(JSON.stringify({ type: 'coop_join', world: 'east' }));      // Bob in Leonida
await wait(200);
const st = coopOf(alice);
check('both participants registered', st && st.active && st.participants.length === 2, JSON.stringify(st?.participants));
alice.ws.send(JSON.stringify({ type: 'coop_reach' }));
await wait(150);
check('one checkpoint not enough to complete', !alice.inbox.some((m) => m.type === 'coop_complete'));
bob.ws.send(JSON.stringify({ type: 'coop_reach' }));
await wait(250);
check('coop completes when both reach (both cities)', alice.inbox.some((m) => m.type === 'coop_complete') && bob.inbox.some((m) => m.type === 'coop_complete'));

// same-city co-op must NOT complete
alice.ws.send(JSON.stringify({ type: 'coop_start', world: 'west' }));
await wait(120);
bob.ws.send(JSON.stringify({ type: 'coop_join', world: 'west' }));
await wait(120);
const before = bob.inbox.filter((m) => m.type === 'coop_complete').length;
alice.ws.send(JSON.stringify({ type: 'coop_reach' }));
bob.ws.send(JSON.stringify({ type: 'coop_reach' }));
await wait(250);
check('same-city co-op does not complete', bob.inbox.filter((m) => m.type === 'coop_complete').length === before);
check('server explains it needs both cities', bob.inbox.some((m) => m.type === 'coop_error'));

// disconnect event
alice.ws.close();
await wait(300);
check('leave broadcast', bob.inbox.some((m) => m.type === 'player_leave' && m.name === 'Alice'));
bob.ws.close();

console.log(failures === 0 ? '\nALL MULTIPLAYER TESTS PASSED' : `\n${failures} MULTIPLAYER TEST(S) FAILED`);
process.exit(failures === 0 ? 0 : 1);
