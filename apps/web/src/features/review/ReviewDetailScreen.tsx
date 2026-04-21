'use client';

import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useEffect, useState } from 'react';


import { PageTitle } from '@/components/layout/PageTitle';
import { Button } from '@/components/ui/Button';
import { Card } from '@/components/ui/Card';
import { SpotBoard } from '@/features/training/SpotBoard';
import { customSpotStore } from '@/lib/customSpotStore';
import { getReviewStore } from '@/lib/review/store';
import type { ReviewEntry } from '@/lib/review/types';

import { actionTypeTitle } from '@pokertrainer/shared';


export function ReviewDetailScreen({ id }: { id: string }) {
  const router = useRouter();
  const [entry, setEntry] = useState<ReviewEntry | null | 'loading'>('loading');
  const [note, setNote] = useState('');

  useEffect(() => {
    let cancelled = false;
    getReviewStore()
      .get(id)
      .then((res) => {
        if (cancelled) return;
        setEntry(res);
        if (res) setNote(res.note ?? '');
      })
      .catch(() => {
        if (!cancelled) setEntry(null);
      });
    return () => {
      cancelled = true;
    };
  }, [id]);

  if (entry === 'loading') {
    return (
      <div className="space-y-4">
        <PageTitle title="Review detail" />
        <Card>Loading...</Card>
      </div>
    );
  }
  if (entry === null) {
    return (
      <div className="space-y-4">
        <PageTitle title="Review detail" />
        <Card>
          <p>Not found.</p>
          <Link href="/review" className="mt-3 inline-block text-sm text-blue-600 underline">
            Back to Review
          </Link>
        </Card>
      </div>
    );
  }

  const saveNote = async () => {
    await getReviewStore().update(entry.id, { note });
  };

  const drillSpot = async () => {
    // Ensure the spot is saved as a custom drillable spot, then navigate to Training.
    const spotId = entry.spot.id || `review-${entry.id}`;
    await customSpotStore.put({
      id: spotId,
      spot: { ...entry.spot, id: spotId, source: entry.spot.source ?? 'gameMode' },
      createdAt: new Date().toISOString(),
    });
    router.push('/train');
  };

  return (
    <div className="space-y-6">
      <PageTitle
        title="Review detail"
        subtitle={`Saved ${new Date(entry.createdAt).toLocaleString()}.`}
      />

      <SpotBoard spot={entry.spot} />

      <section className="space-y-2">
        <h2 className="text-sm font-semibold">Decision</h2>
        <Card className="space-y-1 text-sm">
          <p>
            <span className="font-medium">You played:</span>{' '}
            {actionTypeTitle(entry.action.type)}{' '}
            {entry.action.amount > 0 ? entry.action.amount : ''}
          </p>
          <p>
            <span className="font-medium">Heuristic suggested:</span>{' '}
            {actionTypeTitle(entry.feedback.recommendedAction)}
          </p>
          <p className="text-neutral-500 dark:text-neutral-400">
            {entry.feedback.isBroadlyReasonable
              ? 'Broadly reasonable per rough heuristic.'
              : 'Worth reviewing per rough heuristic.'}
          </p>
        </Card>
      </section>

      <section className="space-y-2">
        <h2 className="text-sm font-semibold">Reasoning</h2>
        <Card className="space-y-2 text-sm text-neutral-700 dark:text-neutral-300">
          <p>{entry.feedback.coachingSummary}</p>
          <p className="italic text-neutral-500 dark:text-neutral-400">
            {entry.feedback.educationalNote}
          </p>
        </Card>
      </section>

      <section className="space-y-2">
        <h2 className="text-sm font-semibold">My note</h2>
        <textarea
          value={note}
          onChange={(e) => setNote(e.target.value)}
          placeholder="Optional self-note on this spot..."
          className="min-h-24 w-full resize-y rounded-xl border border-neutral-200 bg-white p-3 text-sm focus:outline-none focus:ring-2 focus:ring-neutral-400 dark:border-neutral-800 dark:bg-neutral-900"
        />
        <div className="flex gap-2">
          <Button size="sm" variant="default" onClick={saveNote}>
            Save note
          </Button>
          <Button size="sm" variant="outline" onClick={drillSpot}>
            Drill this spot
          </Button>
        </div>
      </section>

      <Link href="/review" className="text-sm text-blue-600 underline">
        Back to Review
      </Link>
    </div>
  );
}
