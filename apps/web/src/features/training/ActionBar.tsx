'use client';

import { useMemo, useState } from 'react';

import { cn } from '@/lib/cn';

import { legalActionsFor } from '@pokertrainer/poker-engine';
import type { DecisionSpot, PlayerAction } from '@pokertrainer/shared';

export function ActionBar({
  spot,
  onChoose,
}: {
  spot: DecisionSpot;
  onChoose: (action: PlayerAction) => void;
}) {
  const legal = useMemo(() => legalActionsFor(spot), [spot]);
  const [showRaise, setShowRaise] = useState(false);
  const [raiseAmount, setRaiseAmount] = useState<number>(
    legal.minimumRaiseTotal ?? spot.amountToCall + 1,
  );

  const canRaiseInput =
    legal.canRaise &&
    legal.minimumRaiseTotal != null &&
    legal.minimumRaiseTotal <= spot.effectiveStack;

  const submitRaise = () => {
    const min = legal.minimumRaiseTotal ?? 0;
    const clamped = Math.max(min, Math.min(raiseAmount, spot.effectiveStack));
    onChoose({ type: 'raise', amount: clamped });
  };

  const quickRaise = (totalFn: () => number) => {
    if (legal.minimumRaiseTotal == null) return;
    const proposed = totalFn();
    const clamped = Math.max(
      legal.minimumRaiseTotal,
      Math.min(proposed, spot.effectiveStack),
    );
    setRaiseAmount(clamped);
  };

  return (
    <div className="overflow-hidden rounded-xl border border-neutral-200 bg-white dark:border-neutral-800 dark:bg-neutral-900">
      <div className="grid grid-cols-4 divide-x divide-neutral-200 dark:divide-neutral-800">
        <ActionButton
          label="Fold"
          disabled={!legal.canFold}
          onClick={() => onChoose({ type: 'fold', amount: 0 })}
          hint="Give up the hand"
        />
        <ActionButton
          label="Check"
          disabled={!legal.canCheck}
          onClick={() => onChoose({ type: 'check', amount: 0 })}
          hint="Pass, no bet"
        />
        <ActionButton
          label={spot.amountToCall > 0 ? `Call ${spot.amountToCall}` : 'Call'}
          disabled={!legal.canCall}
          onClick={() => onChoose({ type: 'call', amount: spot.amountToCall })}
          hint={spot.amountToCall > 0 ? 'Match the bet' : ''}
          variant="primary"
        />
        <ActionButton
          label="Raise"
          disabled={!canRaiseInput}
          onClick={() => setShowRaise((v) => !v)}
          hint={legal.minimumRaiseTotal ? `min ${legal.minimumRaiseTotal}` : ''}
          variant="accent"
          active={showRaise}
        />
      </div>

      {showRaise && canRaiseInput ? (
        <div className="flex flex-col gap-2 border-t border-neutral-200 p-3 text-sm dark:border-neutral-800">
          <div className="flex flex-wrap items-center gap-2">
            <input
              type="number"
              className="h-9 w-24 rounded-lg border border-neutral-200 bg-white px-2 tabular-num focus:outline-none focus:ring-2 focus:ring-neutral-400 dark:border-neutral-700 dark:bg-neutral-950"
              min={legal.minimumRaiseTotal ?? 0}
              max={spot.effectiveStack}
              value={raiseAmount}
              onChange={(e) => setRaiseAmount(Number.parseInt(e.target.value, 10) || 0)}
            />
            <input
              type="range"
              min={legal.minimumRaiseTotal ?? 0}
              max={spot.effectiveStack}
              value={raiseAmount}
              onChange={(e) => setRaiseAmount(Number.parseInt(e.target.value, 10) || 0)}
              className="h-9 flex-1"
            />
            <button
              type="button"
              onClick={submitRaise}
              className="inline-flex h-9 items-center rounded-lg bg-neutral-900 px-3 text-sm font-medium text-white hover:bg-neutral-800 dark:bg-neutral-100 dark:text-neutral-900 dark:hover:bg-neutral-200"
            >
              Confirm
            </button>
          </div>
          <div className="flex flex-wrap gap-2 text-xs">
            <QuickChip
              label="1/2 pot"
              onClick={() =>
                quickRaise(() => spot.amountToCall + Math.max(Math.floor(spot.potSize / 2), 1))
              }
            />
            <QuickChip
              label="3/4 pot"
              onClick={() =>
                quickRaise(() =>
                  spot.amountToCall + Math.max(Math.floor((spot.potSize * 3) / 4), 1),
                )
              }
            />
            <QuickChip
              label="Pot"
              onClick={() => quickRaise(() => spot.amountToCall + Math.max(spot.potSize, 1))}
            />
            <QuickChip label="All-in" onClick={() => setRaiseAmount(spot.effectiveStack)} />
            <span className="ml-auto text-neutral-500 dark:text-neutral-400">
              min {legal.minimumRaiseTotal ?? 0} • stack {spot.effectiveStack}
            </span>
          </div>
        </div>
      ) : null}
    </div>
  );
}

function ActionButton({
  label,
  disabled,
  onClick,
  hint,
  variant = 'default',
  active,
}: {
  label: string;
  disabled?: boolean;
  onClick: () => void;
  hint?: string;
  variant?: 'default' | 'primary' | 'accent';
  active?: boolean;
}) {
  return (
    <button
      type="button"
      onClick={onClick}
      disabled={disabled}
      className={cn(
        'flex min-h-16 flex-col items-center justify-center gap-0.5 px-2 py-3 text-sm font-medium transition disabled:opacity-40',
        variant === 'default'
          ? 'hover:bg-neutral-50 dark:hover:bg-neutral-800'
          : variant === 'primary'
            ? 'hover:bg-neutral-900 hover:text-white dark:hover:bg-neutral-100 dark:hover:text-neutral-900'
            : 'hover:bg-neutral-900 hover:text-white dark:hover:bg-neutral-100 dark:hover:text-neutral-900',
        active && 'bg-neutral-900 text-white dark:bg-neutral-100 dark:text-neutral-900',
      )}
    >
      <span className="tabular-num">{label}</span>
      {hint ? (
        <span
          className={cn(
            'text-[11px] font-normal',
            active ? 'text-neutral-300 dark:text-neutral-600' : 'text-neutral-500',
          )}
        >
          {hint}
        </span>
      ) : null}
    </button>
  );
}

function QuickChip({ label, onClick }: { label: string; onClick: () => void }) {
  return (
    <button
      type="button"
      onClick={onClick}
      className="inline-flex h-7 items-center rounded-full border border-neutral-200 bg-white px-2.5 text-xs text-neutral-700 hover:border-neutral-300 hover:bg-neutral-50 dark:border-neutral-800 dark:bg-neutral-900 dark:text-neutral-300 dark:hover:bg-neutral-800"
    >
      {label}
    </button>
  );
}
