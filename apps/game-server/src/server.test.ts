import { describe, expect, it } from 'vitest';

import type { ClientMessage, ServerMessage } from '@pokertrainer/shared';

import { verifyToken } from './auth';
import { MatchHub } from './matchHub';
import { SessionRegistry } from './sessionRegistry';

function makeSession(reg: SessionRegistry, userId: string) {
  const sent: ServerMessage[] = [];
  const session = reg.attach(userId, userId, (msg) => sent.push(msg));
  return { session, sent };
}

describe('SessionRegistry', () => {
  it('attaches and detaches sessions', () => {
    const reg = new SessionRegistry();
    const a = makeSession(reg, 'alice');
    const b = makeSession(reg, 'bob');
    expect(reg.byUserId('alice')).toBe(a.session);
    expect(reg.byUserId('bob')).toBe(b.session);
    reg.detach(a.session);
    expect(reg.byUserId('alice')).toBeUndefined();
  });

  it('kicks a prior session when the same user reconnects', () => {
    const reg = new SessionRegistry();
    const a = makeSession(reg, 'alice');
    const a2 = makeSession(reg, 'alice');
    expect(a.sent.some((m) => m.type === 'error' && m.code === 'duplicate_session')).toBe(
      true,
    );
    expect(reg.byUserId('alice')).toBe(a2.session);
  });
});

const TEST_QUEUE_CONFIG = {
  initialWindow: 150,
  windowGrowthPerSecond: 50,
  maxWindow: 9999,
  minSeatsToStart: 2,
  maxSeatsToStart: 6,
  partialFillAfterSeconds: 0,
} as const;

describe('MatchHub.enqueue', () => {
  it('emits queueUpdate and pairs two turbo players into matchFound', () => {
    const reg = new SessionRegistry();
    const hub = new MatchHub(reg, {
      startTicking: false,
      queueConfig: { ...TEST_QUEUE_CONFIG },
    });
    const a = makeSession(reg, 'alice');
    const b = makeSession(reg, 'bob');
    hub.handle(a.session, { type: 'joinQueue', mode: 'turbo' } satisfies ClientMessage);
    expect(a.sent.find((m) => m.type === 'queueUpdate')).toBeTruthy();
    hub.handle(b.session, { type: 'joinQueue', mode: 'turbo' } satisfies ClientMessage);
    expect(a.sent.find((m) => m.type === 'matchFound')).toBeTruthy();
    expect(b.sent.find((m) => m.type === 'matchFound')).toBeTruthy();
    expect(a.sent.find((m) => m.type === 'handStart')).toBeTruthy();
    hub.shutdown();
  });

  it('surrender ends the match and sends matchEnd', () => {
    const reg = new SessionRegistry();
    const hub = new MatchHub(reg, {
      startTicking: false,
      queueConfig: { ...TEST_QUEUE_CONFIG },
    });
    const a = makeSession(reg, 'alice');
    const b = makeSession(reg, 'bob');
    hub.handle(a.session, { type: 'joinQueue', mode: 'turbo' });
    hub.handle(b.session, { type: 'joinQueue', mode: 'turbo' });

    const handStart = a.sent.find(
      (m): m is Extract<ServerMessage, { type: 'handStart' }> => m.type === 'handStart',
    );
    expect(handStart).toBeTruthy();

    // Alice surrenders the match \u2014 she is eliminated, Bob wins.
    hub.handle(a.session, { type: 'surrender' });
    expect(a.sent.find((m) => m.type === 'matchEnd')).toBeTruthy();
    expect(b.sent.find((m) => m.type === 'matchEnd')).toBeTruthy();
    hub.shutdown();
  });
});

describe('auth.verifyToken', () => {
  it('decodes an unsigned jwt-ish payload', async () => {
    const header = Buffer.from(JSON.stringify({ alg: 'none' })).toString('base64url');
    const payload = Buffer.from(JSON.stringify({ sub: 'user_42', name: 'u' })).toString(
      'base64url',
    );
    const claims = await verifyToken(`${header}.${payload}.`);
    expect(claims.sub).toBe('user_42');
  });

  it('rejects malformed tokens', async () => {
    await expect(verifyToken('not-a-jwt')).rejects.toThrow();
  });
});
