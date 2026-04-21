import { cn } from '@/lib/cn';

import type { Card as PlayingCard } from '@pokertrainer/shared';
import { rankShortName, SUIT_SYMBOL } from '@pokertrainer/shared';

export function CardGlyph({ card, size = 'md' }: { card: PlayingCard; size?: 'sm' | 'md' | 'lg' }) {
  const isRed = card.suit === 'h' || card.suit === 'd';
  const sizeClass =
    size === 'sm'
      ? 'h-6 min-w-6 px-1 text-[11px]'
      : size === 'lg'
        ? 'h-10 min-w-9 px-2 text-base'
        : 'h-7 min-w-7 px-1.5 text-sm';
  return (
    <span
      className={cn(
        'inline-flex items-center justify-center rounded-md border border-neutral-200 bg-white font-medium dark:border-neutral-700 dark:bg-neutral-950',
        sizeClass,
        isRed
          ? 'text-rose-600 dark:text-rose-400'
          : 'text-neutral-900 dark:text-neutral-100',
      )}
    >
      {rankShortName(card.rank)}
      {SUIT_SYMBOL[card.suit]}
    </span>
  );
}
