'use client';

import { CardGlyph } from '@/components/ui/CardGlyph';
import { cn } from '@/lib/cn';

import type { Card, PlayerAction, PublicHandState } from '@pokertrainer/shared';
import { streetTitle } from '@pokertrainer/shared';

export function PokerTable({
  mySeat,
  hand,
  privateCards,
  onAction,
  onSurrender,
}: {
  mySeat: number;
  hand: PublicHandState;
  privateCards: Card[] | null;
  onAction: (action: PlayerAction) => void;
  onSurrender: () => void;
}) {
  const isMyTurn = hand.currentToAct === mySeat;
  const me = hand.seats.find((s) => s.seat === mySeat);
  const others = hand.seats.filter((s) => s.seat !== mySeat);
  const amountToCall = hand.amountToCall;

  return (
    <div className="space-y-4">
      <div className="overflow-hidden rounded-2xl border border-neutral-200 bg-white dark:border-neutral-800 dark:bg-neutral-900">
        <div className="flex items-center justify-between border-b border-neutral-200 px-4 py-2.5 dark:border-neutral-800">
          <div className="flex items-center gap-2 text-sm">
            <span className="font-semibold">{streetTitle(hand.street)}</span>
            <span className="text-neutral-400">·</span>
            <span className="text-neutral-500">
              Blinds <span className="tabular-num">{hand.smallBlind}/{hand.bigBlind}</span>
            </span>
            <span className="text-neutral-400">·</span>
            <span className="text-neutral-500">
              Hand #<span className="tabular-num">{hand.handNumber}</span>
            </span>
          </div>
          <button
            type="button"
            onClick={onSurrender}
            className="text-xs text-neutral-500 hover:text-red-600"
          >
            Surrender
          </button>
        </div>

        <div className="space-y-5 p-5">
          <div className="text-center">
            <p className="text-[11px] uppercase tracking-wide text-neutral-400">Pot</p>
            <p className="tabular-num text-xl font-semibold">{hand.pot}</p>
          </div>

          <div className="flex flex-wrap items-center justify-center gap-2">
            {hand.board.map((c) => (
              <CardGlyph key={`b${c.rank}${c.suit}`} card={c} size="lg" />
            ))}
            {Array.from({ length: 5 - hand.board.length }).map((_, i) => (
              <span
                key={`slot-${i}`}
                className="h-10 min-w-9 rounded-md border border-dashed border-neutral-200 dark:border-neutral-800"
              />
            ))}
          </div>

          <div className="grid grid-cols-2 gap-2 md:grid-cols-3">
            {others.map((seat) => (
              <SeatChip key={seat.seat} label={seat.displayName} seat={seat} />
            ))}
          </div>

          {me ? (
            <div className="flex items-center justify-between rounded-xl border border-neutral-200 bg-neutral-50 p-3 dark:border-neutral-800 dark:bg-neutral-950">
              <div>
                <p className="text-[11px] uppercase tracking-wide text-neutral-400">You</p>
                <p className="text-sm font-semibold">{me.displayName}</p>
                <p className="tabular-num text-xs text-neutral-500">
                  Stack {me.stack}
                  {isMyTurn ? <span className="ml-2 text-blue-600">Your turn</span> : null}
                </p>
              </div>
              <div className="flex gap-1.5">
                {privateCards?.map((c) => (
                  <CardGlyph key={`p${c.rank}${c.suit}`} card={c} size="lg" />
                ))}
              </div>
            </div>
          ) : null}
        </div>
      </div>

      {isMyTurn ? (
        <ActionRow
          amountToCall={amountToCall}
          minimumRaiseTotal={hand.minimumRaiseTotal}
          effectiveStack={me?.stack ?? 0}
          onAction={onAction}
        />
      ) : null}
    </div>
  );
}

function SeatChip({
  label,
  seat,
}: {
  label: string;
  seat: PublicHandState['seats'][number];
}) {
  return (
    <div
      className={cn(
        'rounded-lg border border-neutral-200 bg-white p-2 text-sm dark:border-neutral-800 dark:bg-neutral-900',
        seat.hasFolded && 'opacity-40',
      )}
    >
      <div className="flex items-center justify-between">
        <span className="truncate font-medium">{label}</span>
        {seat.isAllIn ? (
          <span className="rounded-full bg-red-100 px-1.5 text-[10px] font-medium uppercase tracking-wide text-red-700 dark:bg-red-950 dark:text-red-300">
            All-in
          </span>
        ) : seat.hasFolded ? (
          <span className="rounded-full bg-neutral-100 px-1.5 text-[10px] font-medium uppercase tracking-wide text-neutral-500 dark:bg-neutral-800">
            Fold
          </span>
        ) : null}
      </div>
      <p className="tabular-num text-xs text-neutral-500">
        {seat.stack} chip{seat.stack === 1 ? '' : 's'}
      </p>
    </div>
  );
}

function ActionRow({
  amountToCall,
  minimumRaiseTotal,
  effectiveStack,
  onAction,
}: {
  amountToCall: number;
  minimumRaiseTotal: number | null;
  effectiveStack: number;
  onAction: (action: PlayerAction) => void;
}) {
  const canCheck = amountToCall === 0;
  const canRaise = minimumRaiseTotal != null && minimumRaiseTotal <= effectiveStack;
  return (
    <div className="grid grid-cols-4 divide-x divide-neutral-200 overflow-hidden rounded-xl border border-neutral-200 bg-white dark:divide-neutral-800 dark:border-neutral-800 dark:bg-neutral-900">
      <Action label="Fold" onClick={() => onAction({ type: 'fold', amount: 0 })} />
      <Action
        label="Check"
        disabled={!canCheck}
        onClick={() => onAction({ type: 'check', amount: 0 })}
      />
      <Action
        label={amountToCall > 0 ? `Call ${amountToCall}` : 'Call'}
        disabled={amountToCall === 0}
        onClick={() => onAction({ type: 'call', amount: amountToCall })}
      />
      <Action
        label="Raise"
        disabled={!canRaise}
        onClick={() =>
          onAction({
            type: 'raise',
            amount: Math.min(minimumRaiseTotal ?? effectiveStack, effectiveStack),
          })
        }
      />
    </div>
  );
}

function Action({
  label,
  disabled,
  onClick,
}: {
  label: string;
  disabled?: boolean;
  onClick: () => void;
}) {
  return (
    <button
      type="button"
      disabled={disabled}
      onClick={onClick}
      className="min-h-14 px-3 py-3 text-sm font-medium transition hover:bg-neutral-900 hover:text-white disabled:opacity-40 dark:hover:bg-neutral-100 dark:hover:text-neutral-900"
    >
      {label}
    </button>
  );
}
