'use client';

import { cn } from '@/lib/cn';

export interface SegmentedOption<T extends string> {
  value: T;
  label: string;
}

export function SegmentedControl<T extends string>(props: {
  value: T;
  onChange: (next: T) => void;
  options: readonly SegmentedOption<T>[];
  className?: string;
}) {
  return (
    <div
      className={cn(
        'grid auto-cols-fr grid-flow-col gap-1 rounded-full border border-neutral-200 bg-neutral-50 p-1 text-sm dark:border-neutral-800 dark:bg-neutral-900',
        props.className,
      )}
      role="radiogroup"
    >
      {props.options.map((opt) => {
        const active = opt.value === props.value;
        return (
          <button
            type="button"
            role="radio"
            aria-checked={active}
            key={opt.value}
            onClick={() => props.onChange(opt.value)}
            className={cn(
              'h-8 rounded-full px-3 transition',
              active
                ? 'bg-white text-neutral-900 shadow-sm dark:bg-neutral-950 dark:text-neutral-100'
                : 'text-neutral-600 hover:text-neutral-900 dark:text-neutral-400 dark:hover:text-neutral-100',
            )}
          >
            {opt.label}
          </button>
        );
      })}
    </div>
  );
}
