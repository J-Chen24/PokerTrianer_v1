'use client';

import { useMemo, useState } from 'react';

import { PageTitle } from '@/components/layout/PageTitle';

import { BUILT_IN_STRATEGY_PROFILES, type BuiltInStrategyProfile } from '@pokertrainer/poker-engine';
import type { DecisionSpot } from '@pokertrainer/shared';
import {
  compareSummaries,
  runSimulation,
  strategyProfileOptions,
  summarizeRun,
  type ProfileSummary,
} from '@pokertrainer/simulation-core';


import { ComparisonTable } from './ComparisonTable';
import { ProfilePicker } from './ProfilePicker';
import { ProfileSummaryCard } from './ProfileSummaryCard';

export function SimulationScreen({ spots }: { spots: DecisionSpot[] }) {
  const options = useMemo(() => strategyProfileOptions(), []);
  const [profileA, setProfileA] = useState<BuiltInStrategyProfile>('tightAggressive');
  const [profileB, setProfileB] = useState<BuiltInStrategyProfile>('looseAggressive');
  const [results, setResults] = useState<{
    a: ProfileSummary;
    b: ProfileSummary;
  } | null>(null);

  const runBoth = () => {
    const a = summarizeRun(runSimulation({ profile: profileA, spots }));
    const b = summarizeRun(runSimulation({ profile: profileB, spots }));
    setResults({ a, b });
  };

  return (
    <div className="space-y-5">
      <PageTitle
        title="Simulation"
        subtitle={`Run two heuristic strategy profiles over ${spots.length} built-in spots and compare their rough behavior.`}
      />

      <section className="space-y-3">
        <div className="grid grid-cols-2 gap-3">
          <ProfilePicker
            label="Profile A"
            value={profileA}
            onChange={setProfileA}
            options={options}
          />
          <ProfilePicker
            label="Profile B"
            value={profileB}
            onChange={setProfileB}
            options={options}
          />
        </div>
        <div className="flex flex-wrap items-center gap-2 text-xs text-neutral-500">
          <button
            type="button"
            onClick={runBoth}
            className="inline-flex h-9 items-center rounded-lg bg-neutral-900 px-4 text-sm font-medium text-white hover:bg-neutral-800 dark:bg-neutral-100 dark:text-neutral-900 dark:hover:bg-neutral-200"
          >
            Run simulation
          </button>
          <span className="tabular-num">{spots.length} spots</span>
          <span>Heuristic behavior only, not solver output.</span>
        </div>
      </section>

      {results ? (
        <div className="space-y-4">
          <div className="grid grid-cols-2 gap-3">
            <ProfileSummaryCard summary={results.a} label="A" />
            <ProfileSummaryCard summary={results.b} label="B" />
          </div>
          <ComparisonTable
            diff={compareSummaries(results.a, results.b)}
            labelA={profileA}
            labelB={profileB}
          />
        </div>
      ) : null}
    </div>
  );
}

export const __profiles = BUILT_IN_STRATEGY_PROFILES;
