import { CardGlyph } from '@/components/ui/CardGlyph';
import { cn } from '@/lib/cn';

import type { DecisionSpot } from '@pokertrainer/shared';
import {
  spotDifficultyTitle,
  spotScenarioTitle,
  spotSourceTitle,
  streetTitle,
} from '@pokertrainer/shared';

export function SpotBoard({ spot }: { spot: DecisionSpot }) {
  const emptySlots = 5 - spot.communityCards.length;
  return (
    <section className="overflow-hidden rounded-xl border border-neutral-200 bg-white dark:border-neutral-800 dark:bg-neutral-900">
      <div className="flex items-center gap-2 border-b border-neutral-200 px-4 py-2.5 dark:border-neutral-800">
        <Badge>{streetTitle(spot.street)}</Badge>
        <Badge>{spot.heroPosition}</Badge>
        <Badge tone="muted">{spotScenarioTitle(spot.scenarioType)}</Badge>
        <span className="ml-auto text-[11px] uppercase tracking-wide text-neutral-400">
          {spotSourceTitle(spot.source)} • {spotDifficultyTitle(spot.difficulty)}
        </span>
      </div>

      <div className="space-y-5 px-4 py-5">
        <div>
          <Label>Board</Label>
          <div className="mt-2 flex flex-wrap items-center gap-2">
            {spot.communityCards.map((c) => (
              <CardGlyph key={`b${c.rank}${c.suit}`} card={c} size="lg" />
            ))}
            {Array.from({ length: emptySlots }).map((_, i) => (
              <CardBackSlot key={`empty-${i}`} muted />
            ))}
          </div>
        </div>

        <div>
          <Label>Hero</Label>
          <div className="mt-2 flex items-center gap-2">
            {spot.heroCards.map((c) => (
              <CardGlyph key={`h${c.rank}${c.suit}`} card={c} size="lg" />
            ))}
          </div>
        </div>

        <StakesGrid spot={spot} />
      </div>
    </section>
  );
}

function StakesGrid({ spot }: { spot: DecisionSpot }) {
  return (
    <dl className="grid grid-cols-4 gap-px overflow-hidden rounded-lg border border-neutral-200 bg-neutral-200 text-sm dark:border-neutral-800 dark:bg-neutral-800">
      <StakesCell label="Pot" value={spot.potSize} />
      <StakesCell label="Eff. stack" value={spot.effectiveStack} />
      <StakesCell label="To call" value={spot.amountToCall} highlight={spot.amountToCall > 0} />
      <StakesCell
        label="Min raise"
        value={spot.minimumRaiseTotal}
        placeholder="—"
      />
    </dl>
  );
}

function StakesCell({
  label,
  value,
  highlight,
  placeholder = '0',
}: {
  label: string;
  value: number | null | undefined;
  highlight?: boolean;
  placeholder?: string;
}) {
  const display = value == null ? placeholder : value;
  return (
    <div className="flex flex-col gap-0.5 bg-white px-3 py-2 dark:bg-neutral-900">
      <dt className="text-[11px] uppercase tracking-wide text-neutral-400">{label}</dt>
      <dd
        className={cn(
          'tabular-num text-base font-medium',
          highlight
            ? 'text-neutral-900 dark:text-neutral-100'
            : 'text-neutral-700 dark:text-neutral-300',
        )}
      >
        {display}
      </dd>
    </div>
  );
}

function Label({ children }: { children: React.ReactNode }) {
  return (
    <span className="text-[11px] font-medium uppercase tracking-wide text-neutral-500 dark:text-neutral-400">
      {children}
    </span>
  );
}

function Badge({
  children,
  tone = 'neutral',
}: {
  children: React.ReactNode;
  tone?: 'neutral' | 'muted';
}) {
  return (
    <span
      className={cn(
        'inline-flex h-5 items-center rounded-md px-1.5 text-[11px] font-medium tabular-num',
        tone === 'neutral'
          ? 'bg-neutral-100 text-neutral-800 dark:bg-neutral-800 dark:text-neutral-200'
          : 'text-neutral-500 dark:text-neutral-400',
      )}
    >
      {children}
    </span>
  );
}

function CardBackSlot({ muted }: { muted?: boolean }) {
  return (
    <span
      className={cn(
        'h-10 min-w-9 rounded-md border border-dashed',
        muted
          ? 'border-neutral-200 dark:border-neutral-800'
          : 'border-neutral-300 dark:border-neutral-700',
      )}
    />
  );
}
