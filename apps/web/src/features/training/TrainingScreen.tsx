'use client';

import { useEffect, useMemo, useState } from 'react';

import { PageTitle } from '@/components/layout/PageTitle';
import { customSpotStore } from '@/lib/customSpotStore';
import { getReviewStore } from '@/lib/review/store';
import type { ReviewEntry } from '@/lib/review/types';

import type { DecisionSpot } from '@pokertrainer/shared';
import {
  applyFilters,
  DEFAULT_FILTER_STATE,
  summarize,
  type TrainingDecisionRecord,
  type TrainingFilterState,
  type TrainingSessionState,
  startSession,
  currentSpot,
  recordDecision,
  advance,
} from '@pokertrainer/training-core';

import { ActionBar } from './ActionBar';
import { FeedbackPanel } from './FeedbackPanel';
import { FilterBar } from './FilterBar';
import { SessionBar } from './SessionBar';
import { SessionSummaryCard } from './SessionSummaryCard';
import { SpotBoard } from './SpotBoard';

async function persistReview(record: TrainingDecisionRecord): Promise<void> {
  try {
    const entry: ReviewEntry = {
      id: crypto.randomUUID(),
      spotId: record.spot.id,
      spot: record.spot,
      action: record.action,
      feedback: record.feedback,
      source: 'training',
      handId: null,
      tags: [],
      note: null,
      createdAt: record.timestamp,
    };
    await getReviewStore().append(entry);
  } catch {
    // IndexedDB unavailable (SSR / private mode) — silently skip.
  }
}

export function TrainingScreen({ builtInSpots }: { builtInSpots: DecisionSpot[] }) {
  const [customSpots, setCustomSpots] = useState<DecisionSpot[]>([]);
  const [appliedFilter, setAppliedFilter] =
    useState<TrainingFilterState>(DEFAULT_FILTER_STATE);
  const allSpots = useMemo(
    () => [...builtInSpots, ...customSpots],
    [builtInSpots, customSpots],
  );
  const [session, setSession] = useState<TrainingSessionState>(() =>
    startSession(applyFilters(builtInSpots, DEFAULT_FILTER_STATE)),
  );
  const [pendingFeedback, setPendingFeedback] = useState<TrainingDecisionRecord | null>(
    null,
  );

  useEffect(() => {
    let cancelled = false;
    customSpotStore
      .list()
      .then((list) => {
        if (cancelled) return;
        const spots = list.map((e) => e.spot);
        setCustomSpots(spots);
      })
      .catch(() => {});
    return () => {
      cancelled = true;
    };
  }, []);

  const filtered = useMemo(
    () => applyFilters(allSpots, appliedFilter),
    [allSpots, appliedFilter],
  );
  const spot = currentSpot(session);
  const reasonableCount = session.decisions.filter(
    (d) => d.feedback.isBroadlyReasonable,
  ).length;

  const onApplyFilter = (next: TrainingFilterState) => {
    setAppliedFilter(next);
    setSession(startSession(applyFilters(allSpots, next)));
    setPendingFeedback(null);
  };

  const onChooseAction = (action: Parameters<typeof recordDecision>[1]) => {
    const result = recordDecision(session, action);
    if (!result) return;
    setSession(result.state);
    setPendingFeedback(result.record);
    void persistReview(result.record);
  };

  const onNextSpot = () => {
    setSession((s) => advance(s));
    setPendingFeedback(null);
  };

  const onRestart = () => {
    setSession(startSession(filtered));
    setPendingFeedback(null);
  };

  return (
    <div className="space-y-5">
      <PageTitle
        title="Training"
        subtitle="Texas Hold'em decision drills — heuristic feedback, not solver output."
      />

      <FilterBar
        filter={appliedFilter}
        onApply={onApplyFilter}
        resultCount={filtered.length}
      />

      <SessionBar
        index={session.currentIndex}
        total={session.spots.length}
        completed={session.decisions.length}
        reasonable={reasonableCount}
      />

      {session.complete ? (
        <SessionSummaryCard summary={summarize(session.decisions)} onRestart={onRestart} />
      ) : spot ? (
        <div className="space-y-4">
          <SpotBoard spot={spot} />
          {pendingFeedback ? (
            <FeedbackPanel record={pendingFeedback} onNext={onNextSpot} />
          ) : (
            <ActionBar spot={spot} onChoose={onChooseAction} />
          )}
        </div>
      ) : (
        <div className="rounded-xl border border-dashed border-neutral-200 bg-white p-6 text-sm text-neutral-600 dark:border-neutral-800 dark:bg-neutral-900 dark:text-neutral-400">
          No spots match the current filters. Widen the filter or add a custom spot.
        </div>
      )}
    </div>
  );
}
