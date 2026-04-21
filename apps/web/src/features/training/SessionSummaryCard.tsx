'use client';

import type { SessionSummary } from '@pokertrainer/training-core';

export function SessionSummaryCard({
  summary,
  onRestart,
}: {
  summary: SessionSummary;
  onRestart: () => void;
}) {
  const pct = Math.round(summary.reasonableRate * 100);
  return (
    <div className="overflow-hidden rounded-xl border border-neutral-200 bg-white dark:border-neutral-800 dark:bg-neutral-900">
      <div className="flex items-center justify-between border-b border-neutral-200 px-4 py-3 dark:border-neutral-800">
        <div>
          <p className="text-sm font-medium">Session complete</p>
          <p className="text-xs text-neutral-500 dark:text-neutral-400">
            Heuristic review — not solver output.
          </p>
        </div>
        <button
          type="button"
          onClick={onRestart}
          className="inline-flex h-9 items-center rounded-lg bg-neutral-900 px-4 text-sm font-medium text-white hover:bg-neutral-800 dark:bg-neutral-100 dark:text-neutral-900 dark:hover:bg-neutral-200"
        >
          Restart
        </button>
      </div>
      <div className="grid grid-cols-3 divide-x divide-neutral-200 text-center text-sm dark:divide-neutral-800">
        <Stat label="Decisions" value={summary.totalDecisions} />
        <Stat label="PlayScore" value={`${pct}%`} />
        <Stat label="Reasonable" value={summary.reasonableDecisions} />
      </div>
      <div className="grid grid-cols-4 divide-x divide-neutral-200 border-t border-neutral-200 text-center text-xs dark:divide-neutral-800 dark:border-neutral-800">
        <MiniStat label="Premium" value={summary.premiumCount} />
        <MiniStat label="Strong" value={summary.strongCount} />
        <MiniStat label="Medium" value={summary.mediumCount} />
        <MiniStat label="Weak" value={summary.weakCount} />
      </div>
      {summary.topConcept ? (
        <div className="border-t border-neutral-200 px-4 py-3 text-sm text-neutral-700 dark:border-neutral-800 dark:text-neutral-300">
          Most frequent theme:{' '}
          <strong className="font-medium">{summary.topConcept}</strong>
        </div>
      ) : null}
    </div>
  );
}

function Stat({ label, value }: { label: string; value: React.ReactNode }) {
  return (
    <div className="flex flex-col gap-0.5 py-3">
      <span className="text-[11px] uppercase tracking-wide text-neutral-400">{label}</span>
      <span className="tabular-num text-base font-semibold">{value}</span>
    </div>
  );
}

function MiniStat({ label, value }: { label: string; value: number }) {
  return (
    <div className="flex flex-col gap-0.5 py-2">
      <span className="text-[10px] uppercase tracking-wide text-neutral-400">{label}</span>
      <span className="tabular-num font-medium">{value}</span>
    </div>
  );
}
