'use client';

import Link from 'next/link';
import { useEffect, useMemo, useState } from 'react';


import { PageTitle } from '@/components/layout/PageTitle';
import { Button } from '@/components/ui/Button';
import { Card } from '@/components/ui/Card';
import { CardGlyph } from '@/components/ui/CardGlyph';
import { getReviewStore } from '@/lib/review/store';
import type { ReviewEntry } from '@/lib/review/types';

import { actionTypeTitle, handStrengthTitle, streetTitle } from '@pokertrainer/shared';

export function ReviewListScreen() {
  const [entries, setEntries] = useState<ReviewEntry[] | null>(null);

  useEffect(() => {
    let cancelled = false;
    getReviewStore()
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

  const reasonableRate = useMemo(() => {
    if (!entries || entries.length === 0) return 0;
    const r = entries.filter((e) => e.feedback.isBroadlyReasonable).length;
    return Math.round((r / entries.length) * 100);
  }, [entries]);

  const clearAll = async () => {
    if (!window.confirm('Clear all saved review entries?')) return;
    await getReviewStore().clear();
    setEntries([]);
  };

  return (
    <div className="space-y-6">
      <PageTitle
        title="Review"
        subtitle="Past training decisions. Stored locally on this device."
      />
      {entries === null ? (
        <Card>Loading...</Card>
      ) : entries.length === 0 ? (
        <Card>
          <p className="text-sm text-neutral-600 dark:text-neutral-400">
            No reviewed decisions yet. Complete a training spot and it will show up here.
          </p>
        </Card>
      ) : (
        <>
          <Card className="flex items-center justify-between">
            <div className="text-sm">
              <p className="font-medium">
                <span className="tabular-num">{entries.length}</span> decisions saved
              </p>
              <p className="text-neutral-500 dark:text-neutral-400">
                <span className="tabular-num">{reasonableRate}%</span> broadly reasonable
                (rough heuristic).
              </p>
            </div>
            <Button size="sm" variant="outline" onClick={clearAll}>
              Clear
            </Button>
          </Card>
          <ul className="space-y-2">
            {entries.map((entry) => (
              <li key={entry.id}>
                <Link
                  href={`/review/${entry.id}`}
                  className="block rounded-xl border border-neutral-200 bg-white p-4 transition hover:border-neutral-300 dark:border-neutral-800 dark:bg-neutral-900 dark:hover:border-neutral-700"
                >
                  <div className="flex items-center justify-between">
                    <div className="flex items-center gap-2">
                      {entry.spot.heroCards.map((c) => (
                        <CardGlyph key={`${c.rank}${c.suit}`} card={c} size="sm" />
                      ))}
                      <span className="text-sm font-medium">
                        {streetTitle(entry.spot.street)} · {entry.spot.heroPosition}
                      </span>
                      {entry.source === 'ranked' ? (
                        <span className="ml-1 inline-flex h-4 items-center rounded-full bg-blue-100 px-1.5 text-[10px] font-medium uppercase tracking-wide text-blue-700 dark:bg-blue-950 dark:text-blue-300">
                          Ranked
                        </span>
                      ) : null}
                    </div>
                    <span
                      className={
                        entry.feedback.isBroadlyReasonable
                          ? 'inline-flex h-5 items-center rounded-full bg-emerald-50 px-2 text-[11px] font-medium text-emerald-700 dark:bg-emerald-950 dark:text-emerald-300'
                          : 'inline-flex h-5 items-center rounded-full bg-amber-50 px-2 text-[11px] font-medium text-amber-700 dark:bg-amber-950 dark:text-amber-300'
                      }
                    >
                      {entry.feedback.isBroadlyReasonable ? 'OK' : 'Review'}
                    </span>
                  </div>
                  <div className="mt-2 flex justify-between text-xs text-neutral-500 dark:text-neutral-400">
                    <span>
                      You {actionTypeTitle(entry.action.type)}{' '}
                      {entry.action.amount > 0 ? entry.action.amount : ''} → Heuristic
                      suggests {actionTypeTitle(entry.feedback.recommendedAction)}
                    </span>
                    <span className="tabular-num">
                      {handStrengthTitle(entry.feedback.handStrength)}
                    </span>
                  </div>
                </Link>
              </li>
            ))}
          </ul>
        </>
      )}
    </div>
  );
}
