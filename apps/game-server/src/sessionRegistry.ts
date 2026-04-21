import type { ServerMessage } from '@pokertrainer/shared';

export interface Session {
  readonly id: string;
  readonly userId: string;
  readonly displayName: string;
  send(msg: ServerMessage): void;
  currentMatchId: string | null;
}

export class SessionRegistry {
  private readonly byId = new Map<string, Session>();
  private readonly byUser = new Map<string, Session>();
  private counter = 0;

  attach(
    userId: string,
    displayName: string,
    send: (msg: ServerMessage) => void,
  ): Session {
    this.counter += 1;
    const session: Session = {
      id: `s${this.counter}`,
      userId,
      displayName,
      send,
      currentMatchId: null,
    };
    this.byId.set(session.id, session);
    const prior = this.byUser.get(userId);
    if (prior) {
      try {
        prior.send({ type: 'error', code: 'duplicate_session', message: 'Reconnected elsewhere' });
      } catch {
        /* ignore */
      }
    }
    this.byUser.set(userId, session);
    return session;
  }

  detach(session: Session): void {
    this.byId.delete(session.id);
    if (this.byUser.get(session.userId) === session) {
      this.byUser.delete(session.userId);
    }
  }

  byUserId(userId: string): Session | undefined {
    return this.byUser.get(userId);
  }

  all(): Session[] {
    return Array.from(this.byId.values());
  }
}
