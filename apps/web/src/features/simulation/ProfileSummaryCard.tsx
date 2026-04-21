import { builtInProfileTitle } from '@pokertrainer/poker-engine';
import type { ProfileSummary } from '@pokertrainer/simulation-core';

export function ProfileSummaryCard({
  summary,
  label,
}: {
  summary: ProfileSummary;
  label: string;
}) {
  const reasonablePct = Math.round(summary.reasonableRate * 100);
  return (
    <div className="overflow-hidden rounded-xl border border-neutral-200 bg-white dark:border-neutral-800 dark:bg-neutral-900">
      <div className="flex items-center justify-between border-b border-neutral-200 px-3 py-2 dark:border-neutral-800">
        <span className="text-[11px] uppercase tracking-wide text-neutral-400">
          Profile {label}
        </span>
        <span className="text-sm font-medium">{builtInProfileTitle(summary.profile)}</span>
      </div>
      <div className="grid grid-cols-2 divide-x divide-neutral-200 text-center dark:divide-neutral-800">
        <Stat label="Reasonable" value={`${reasonablePct}%`} />
        <Stat label="Aggression" value={summary.aggressionFactor.toFixed(2)} />
      </div>
      <div className="grid grid-cols-4 divide-x divide-neutral-200 border-t border-neutral-200 text-center dark:divide-neutral-800 dark:border-neutral-800">
        <Mini label="Fold" value={summary.actionBreakdown.fold} />
        <Mini label="Check" value={summary.actionBreakdown.check} />
        <Mini label="Call" value={summary.actionBreakdown.call} />
        <Mini label="Raise" value={summary.actionBreakdown.raise} />
      </div>
    </div>
  );
}

function Stat({ label, value }: { label: string; value: string }) {
  return (
    <div className="flex flex-col gap-0.5 py-3">
      <span className="text-[11px] uppercase tracking-wide text-neutral-400">{label}</span>
      <span className="tabular-num text-base font-semibold">{value}</span>
    </div>
  );
}

function Mini({ label, value }: { label: string; value: number }) {
  return (
    <div className="flex flex-col gap-0.5 py-2">
      <span className="text-[10px] uppercase tracking-wide text-neutral-400">{label}</span>
      <span className="tabular-num font-medium">{value}</span>
    </div>
  );
}
