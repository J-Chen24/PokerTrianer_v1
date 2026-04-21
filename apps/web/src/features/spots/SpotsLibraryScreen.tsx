'use client';

import { Plus, Trash2 } from 'lucide-react';
import Link from 'next/link';
import { useEffect, useState } from 'react';


import { PageTitle } from '@/components/layout/PageTitle';
import { CardGlyph } from '@/components/ui/CardGlyph';
import { customSpotStore, type CustomSpotEntry } from '@/lib/customSpotStore';

import { spotSourceTitle, spotDifficultyTitle, streetTitle } from '@pokertrainer/shared';

export function SpotsLibraryScreen() {
  const [entries, setEntries] = useState<CustomSpotEntry[] | null>(null);

  useEffect(() => {
    let cancelled = false;
    customSpotStore
      .list()
      .then((list) => {
        if (!cancelled) setEntries(list);
      })
      .catch(() => {
        if (!cancelled) setEntries([]);
      });
    return () => {
      cancelled = true;
    };
  }, []);

  const remove = async (id: string) => {
    if (!window.confirm('Delete this spot?')) return;
    await customSpotStore.remove(id);
    setEntries((prev) => (prev ?? []).filter((e) => e.id !== id));
  };

  return (
    <div className="space-y-5">
      <PageTitle
        title="Spots"
        subtitle="Custom decision spots saved on this device."
      />
      <div>
        <Link
          href="/spots/new"
          className="inline-flex h-9 items-center gap-1 rounded-lg bg-neutral-900 px-3 text-sm font-medium text-white hover:bg-neutral-800 dark:bg-neutral-100 dark:text-neutral-900 dark:hover:bg-neutral-200"
        >
          <Plus size={14} /> New spot
        </Link>
      </div>

      {entries === null ? (
        <div className="rounded-xl border border-neutral-200 bg-white p-4 text-sm dark:border-neutral-800 dark:bg-neutral-900">
          Loading...
        </div>
      ) : entries.length === 0 ? (
        <div className="rounded-xl border border-dashed border-neutral-300 bg-neutral-50 p-6 text-sm text-neutral-600 dark:border-neutral-700 dark:bg-neutral-900 dark:text-neutral-400">
          No custom spots yet. Create one to practice a specific situation, then drill
          it from Training.
        </div>
      ) : (
        <ul className="space-y-2">
          {entries.map((e) => (
            <li
              key={e.id}
              className="flex items-center gap-3 rounded-xl border border-neutral-200 bg-white p-4 dark:border-neutral-800 dark:bg-neutral-900"
            >
              <div className="flex items-center gap-1">
                {e.spot.heroCards.map((c) => (
                  <CardGlyph key={`${c.rank}${c.suit}`} card={c} size="sm" />
                ))}
              </div>
              <div className="flex-1">
                <Link
                  href={`/spots/${e.id}`}
                  className="block text-sm font-medium hover:underline"
                >
                  {streetTitle(e.spot.street)} \u00B7 {e.spot.heroPosition}
                </Link>
                <p className="text-xs text-neutral-500 dark:text-neutral-400">
                  {spotSourceTitle(e.spot.source)} \u00B7{' '}
                  {spotDifficultyTitle(e.spot.difficulty)}
                </p>
              </div>
              <button
                type="button"
                onClick={() => remove(e.id)}
                aria-label="Delete spot"
                className="inline-flex h-8 w-8 items-center justify-center rounded-lg text-neutral-500 hover:bg-neutral-100 hover:text-red-600 dark:hover:bg-neutral-800"
              >
                <Trash2 size={14} />
              </button>
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}
