'use client';

import { useMemo, useState } from 'react';

import { PageTitle } from '@/components/layout/PageTitle';
import { cn } from '@/lib/cn';
import { customSpotStore } from '@/lib/customSpotStore';
import { getReviewStore } from '@/lib/review/store';
import type { ReviewEntry } from '@/lib/review/types';

import { analyzeSpot } from '@pokertrainer/poker-engine';
import type {
  Card,
  MatchMode,
  PlayerAction,
  PublicHandState,
  ServerMessage,
} from '@pokertrainer/shared';
import { matchModeTitle, matchModeLevelSeconds } from '@pokertrainer/shared';

import { buildClientDecisionSpot } from './buildClientDecisionSpot';
import { MatchResultCard } from './MatchResultCard';
import { PokerTable } from './PokerTable';
import { useRankedSocket } from './useRankedSocket';


const MODES: Array<{ value: MatchMode; blurb: string; target: string }> = [
  {
    value: 'hyper',
    blurb: '90s blind levels. Aggressive escalation, quick matches.',
    target: '~8-12 min',
  },
  {
    value: 'turbo',
    blurb: '2min blind levels. Balanced pace. Surrender allowed.',
    target: '~15-20 min',
  },
  {
    value: 'standard',
    blurb: '3min blind levels. More play per level. Surrender allowed.',
    target: '~25-35 min',
  },
];

function getGuestId(): string {
  if (typeof window === 'undefined') return 'guest';
  const key = 'pt-guest-id';
  let id = window.localStorage.getItem(key);
  if (!id) {
    id = `guest-${Math.random().toString(36).slice(2, 10)}`;
    window.localStorage.setItem(key, id);
  }
  return id;
}

export function PlayScreen() {
  const wsUrl = useMemo(() => {
    if (typeof window === 'undefined') return 'ws://localhost:3001';
    const host = process.env.NEXT_PUBLIC_GAME_SERVER_URL ?? 'ws://localhost:3001';
    return host;
  }, []);
  const [mode, setMode] = useState<MatchMode | null>(null);
  const { state, messages, send, connect } = useRankedSocket({
    url: wsUrl,
    userId: typeof window === 'undefined' ? 'guest' : getGuestId(),
    displayName:
      typeof window === 'undefined' ? 'Guest' : getGuestId().replace('guest-', 'P-'),
  });

  // Derived state from the message log
  const hand = lastOfType(messages, 'handStart') ?? lastOfType(messages, 'publicState');
  const latestPublic: PublicHandState | null = hand
    ? (hand as Extract<ServerMessage, { type: 'handStart' | 'publicState' }>).hand
    : null;
  const matchFound = lastOfType(messages, 'matchFound');
  const matchEnd = lastOfType(messages, 'matchEnd');
  const privateState = lastOfType(messages, 'privateState');
  const mySeat =
    matchFound && matchFound.type === 'matchFound' ? matchFound.seat : null;
  const queueUpdate = lastOfType(messages, 'queueUpdate');

  const joinQueue = (m: MatchMode) => {
    setMode(m);
    connect();
    // Give socket a moment to open if it was idle, then send join
    setTimeout(() => send({ type: 'joinQueue', mode: m }), 150);
  };

  return (
    <div className="space-y-5">
      <PageTitle
        title="Ranked Play"
        subtitle="6-max Sit-and-Go. Placement + PlayScore drive your MMR."
      />

      {matchEnd && matchEnd.type === 'matchEnd' ? (
        <MatchResultCard
          placements={matchEnd.placements}
          onRematch={() => mode && joinQueue(mode)}
        />
      ) : latestPublic && mySeat != null ? (
        <PokerTable
          mySeat={mySeat}
          hand={latestPublic}
          privateCards={
            privateState && privateState.type === 'privateState'
              ? privateState.privateCards.cards
              : null
          }
          onAction={(action) => {
            const holeCards =
              privateState && privateState.type === 'privateState'
                ? privateState.privateCards.cards
                : null;
            void persistRankedDecision(latestPublic, mySeat, holeCards, action);
            send({
              type: 'action',
              handId: latestPublic.handId,
              action,
            });
          }}
          onSurrender={() => send({ type: 'surrender' })}
        />
      ) : (
        <QueueView
          state={state}
          mode={mode}
          waiting={
            queueUpdate && queueUpdate.type === 'queueUpdate' ? queueUpdate.waiting : 0
          }
          onPickMode={joinQueue}
        />
      )}
    </div>
  );
}

function QueueView({
  state,
  mode,
  waiting,
  onPickMode,
}: {
  state: string;
  mode: MatchMode | null;
  waiting: number;
  onPickMode: (mode: MatchMode) => void;
}) {
  return (
    <div className="space-y-3">
      {MODES.map((m) => {
        const active = m.value === mode;
        return (
          <button
            key={m.value}
            type="button"
            onClick={() => onPickMode(m.value)}
            className={cn(
              'flex w-full flex-col items-start rounded-xl border p-4 text-left transition',
              active
                ? 'border-neutral-900 bg-neutral-900 text-white dark:border-neutral-100 dark:bg-neutral-100 dark:text-neutral-900'
                : 'border-neutral-200 bg-white hover:border-neutral-300 dark:border-neutral-800 dark:bg-neutral-900',
            )}
          >
            <div className="flex w-full items-center justify-between">
              <span className="text-sm font-semibold">{matchModeTitle(m.value)}</span>
              <span
                className={cn(
                  'text-[11px] uppercase tracking-wide',
                  active ? 'text-white/70 dark:text-neutral-900/70' : 'text-neutral-500',
                )}
              >
                {m.target}
              </span>
            </div>
            <p className={cn('mt-1 text-xs', active ? 'text-white/80 dark:text-neutral-900/80' : 'text-neutral-500')}>
              {m.blurb}
            </p>
            <p className={cn('mt-1 text-[11px] tabular-num', active ? 'text-white/60 dark:text-neutral-900/60' : 'text-neutral-400')}>
              blind level {matchModeLevelSeconds(m.value)}s
            </p>
          </button>
        );
      })}
      <div className="rounded-lg border border-dashed border-neutral-200 bg-neutral-50 p-3 text-xs text-neutral-600 dark:border-neutral-800 dark:bg-neutral-900 dark:text-neutral-400">
        {mode ? (
          state === 'open' ? (
            <>
              In queue for <strong>{matchModeTitle(mode)}</strong>.{' '}
              <span className="tabular-num">{waiting}</span> waiting.
            </>
          ) : state === 'connecting' ? (
            <>Connecting to game server...</>
          ) : state === 'closed' ? (
            <>Game server unreachable. Make sure it is running.</>
          ) : (
            <>Ready.</>
          )
        ) : (
          <>Pick a queue above to start.</>
        )}
      </div>
    </div>
  );
}

async function persistRankedDecision(
  hand: PublicHandState,
  heroSeat: number,
  heroCards: Card[] | null,
  action: PlayerAction,
): Promise<void> {
  if (!heroCards || heroCards.length < 2) return;
  const [a, b] = heroCards;
  if (!a || !b) return;
  try {
    const spotId = `ranked-${hand.handId}-${heroSeat}-${hand.street}`;
    const spot = buildClientDecisionSpot({
      spotId,
      hand,
      heroSeat,
      heroCards: [a, b],
    });
    if (!spot) return;
    const feedback = analyzeSpot(spot, action);
    const entry: ReviewEntry = {
      id: crypto.randomUUID(),
      spotId: spot.id,
      spot,
      action,
      feedback,
      source: 'ranked',
      handId: hand.handId,
      tags: [`ranked-${hand.street}`],
      note: null,
      createdAt: new Date().toISOString(),
    };
    await getReviewStore().append(entry);
    // Also save as a drillable custom spot (source: 'gameMode') so the user
    // can replay it from Training's Game Mode filter.
    await customSpotStore.put({
      id: spotId,
      spot,
      createdAt: new Date().toISOString(),
    });
  } catch {
    /* IndexedDB unavailable (SSR / private mode) \u2014 silently skip. */
  }
}

function lastOfType<T extends ServerMessage['type']>(
  messages: ServerMessage[],
  type: T,
): Extract<ServerMessage, { type: T }> | null {
  for (let i = messages.length - 1; i >= 0; i -= 1) {
    const m = messages[i];
    if (m && m.type === type) return m as Extract<ServerMessage, { type: T }>;
  }
  return null;
}
