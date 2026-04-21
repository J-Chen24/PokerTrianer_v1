'use client';

import { ChevronDown, Filter, Check } from 'lucide-react';
import { useState } from 'react';

import { cn } from '@/lib/cn';

import type { SpotSourceFilter } from '@pokertrainer/shared';
import type {
  DifficultyFilter,
  StreetFilter,
  TrainingFilterState,
} from '@pokertrainer/training-core';


type SourceOpt = { value: SpotSourceFilter; label: string };
type StreetOpt = { value: StreetFilter; label: string };
type DiffOpt = { value: DifficultyFilter; label: string };

const SOURCE_OPTIONS: SourceOpt[] = [
  { value: 'all', label: 'All sources' },
  { value: 'builtIn', label: 'Built-In' },
  { value: 'custom', label: 'Custom' },
  { value: 'gameMode', label: 'Game Mode' },
];
const STREET_OPTIONS: StreetOpt[] = [
  { value: 'all', label: 'Any street' },
  { value: 'preflop', label: 'Preflop' },
  { value: 'flop', label: 'Flop' },
  { value: 'turn', label: 'Turn' },
  { value: 'river', label: 'River' },
];
const DIFF_OPTIONS: DiffOpt[] = [
  { value: 'all', label: 'Any difficulty' },
  { value: 'easy', label: 'Easy' },
  { value: 'medium', label: 'Medium' },
  { value: 'hard', label: 'Hard' },
];

export function FilterBar({
  filter,
  onApply,
  resultCount,
}: {
  filter: TrainingFilterState;
  onApply: (next: TrainingFilterState) => void;
  resultCount: number;
}) {
  const [draft, setDraft] = useState(filter);
  const dirty =
    draft.source !== filter.source ||
    draft.street !== filter.street ||
    draft.difficulty !== filter.difficulty;

  const reset = () => {
    const cleared: TrainingFilterState = { source: 'all', street: 'all', difficulty: 'all' };
    setDraft(cleared);
    onApply(cleared);
  };

  return (
    <div className="flex flex-wrap items-center gap-2">
      <Filter className="text-neutral-400" size={14} />
      <Chip<SpotSourceFilter>
        options={SOURCE_OPTIONS}
        value={draft.source}
        onChange={(v) => setDraft((d) => ({ ...d, source: v }))}
      />
      <Chip<StreetFilter>
        options={STREET_OPTIONS}
        value={draft.street}
        onChange={(v) => setDraft((d) => ({ ...d, street: v }))}
      />
      <Chip<DifficultyFilter>
        options={DIFF_OPTIONS}
        value={draft.difficulty}
        onChange={(v) => setDraft((d) => ({ ...d, difficulty: v }))}
      />

      <div className="ml-auto flex items-center gap-2 text-[11px] text-neutral-500">
        <span className="tabular-num">{resultCount} spots</span>
        <button
          type="button"
          onClick={reset}
          className="h-7 rounded-full px-2 hover:bg-neutral-100 dark:hover:bg-neutral-800"
        >
          Reset
        </button>
        <button
          type="button"
          onClick={() => onApply(draft)}
          disabled={!dirty}
          className="h-7 rounded-full bg-neutral-900 px-3 font-medium text-white hover:bg-neutral-800 disabled:opacity-40 dark:bg-neutral-100 dark:text-neutral-900 dark:hover:bg-neutral-200"
        >
          Apply
        </button>
      </div>
    </div>
  );
}

function Chip<T extends string>({
  options,
  value,
  onChange,
}: {
  options: { value: T; label: string }[];
  value: T;
  onChange: (next: T) => void;
}) {
  const [open, setOpen] = useState(false);
  const current = options.find((o) => o.value === value);
  const isFiltered = value !== 'all';
  return (
    <div className="relative">
      <button
        type="button"
        onClick={() => setOpen((v) => !v)}
        className={cn(
          'inline-flex h-7 items-center gap-1 rounded-full border px-2.5 text-xs',
          isFiltered
            ? 'border-neutral-900 bg-neutral-900 text-white dark:border-neutral-100 dark:bg-neutral-100 dark:text-neutral-900'
            : 'border-neutral-200 bg-white text-neutral-700 hover:border-neutral-300 dark:border-neutral-800 dark:bg-neutral-900 dark:text-neutral-200 dark:hover:border-neutral-700',
        )}
      >
        {current?.label}
        <ChevronDown size={12} />
      </button>
      {open ? (
        <>
          <button
            type="button"
            aria-label="Close menu"
            onClick={() => setOpen(false)}
            className="fixed inset-0 z-10 cursor-default"
          />
          <div className="absolute left-0 top-9 z-20 min-w-36 overflow-hidden rounded-lg border border-neutral-200 bg-white shadow-md dark:border-neutral-800 dark:bg-neutral-900">
            {options.map((opt) => {
              const active = opt.value === value;
              return (
                <button
                  type="button"
                  key={opt.value}
                  onClick={() => {
                    onChange(opt.value);
                    setOpen(false);
                  }}
                  className={cn(
                    'flex w-full items-center gap-2 px-3 py-2 text-left text-sm',
                    active
                      ? 'bg-neutral-100 dark:bg-neutral-800'
                      : 'hover:bg-neutral-50 dark:hover:bg-neutral-800',
                  )}
                >
                  <span className="flex-1">{opt.label}</span>
                  {active ? <Check size={14} className="text-neutral-500" /> : null}
                </button>
              );
            })}
          </div>
        </>
      ) : null}
    </div>
  );
}
