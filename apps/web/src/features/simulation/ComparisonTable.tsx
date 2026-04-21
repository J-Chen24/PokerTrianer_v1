import { builtInProfileTitle } from '@pokertrainer/poker-engine';
import type { BuiltInStrategyProfile } from '@pokertrainer/poker-engine';
import type { HeadToHeadDiff, ActionBreakdown } from '@pokertrainer/simulation-core';

export function ComparisonTable({
  diff,
  labelA,
  labelB,
}: {
  diff: HeadToHeadDiff;
  labelA: BuiltInStrategyProfile;
  labelB: BuiltInStrategyProfile;
}) {
  return (
    <div className="overflow-hidden rounded-xl border border-neutral-200 bg-white dark:border-neutral-800 dark:bg-neutral-900">
      <SectionHeader title="By street" />
      <BreakdownTable rows={diff.byStreet} labelA={labelA} labelB={labelB} />
      <SectionHeader title="By hand strength" />
      <BreakdownTable rows={diff.byStrength} labelA={labelA} labelB={labelB} />
    </div>
  );
}

function SectionHeader({ title }: { title: string }) {
  return (
    <div className="border-b border-neutral-200 bg-neutral-50 px-3 py-1.5 text-[11px] font-semibold uppercase tracking-wide text-neutral-500 dark:border-neutral-800 dark:bg-neutral-900">
      {title}
    </div>
  );
}

function BreakdownTable({
  rows,
  labelA,
  labelB,
}: {
  rows: Record<string, { a: ActionBreakdown; b: ActionBreakdown }>;
  labelA: BuiltInStrategyProfile;
  labelB: BuiltInStrategyProfile;
}) {
  const keys = Object.keys(rows).sort();
  return (
    <div className="divide-y divide-neutral-200 dark:divide-neutral-800">
      <div className="grid grid-cols-9 gap-px bg-neutral-100 text-[11px] font-medium uppercase tracking-wide text-neutral-500 dark:bg-neutral-800">
        <HeadCell className="col-span-1">Key</HeadCell>
        <HeadCell className="col-span-4 text-left">{builtInProfileTitle(labelA)}</HeadCell>
        <HeadCell className="col-span-4 text-left">{builtInProfileTitle(labelB)}</HeadCell>
      </div>
      {keys.map((k) => {
        const row = rows[k];
        if (!row) return null;
        return (
          <div
            key={k}
            className="grid grid-cols-9 items-center gap-px bg-neutral-100 text-sm dark:bg-neutral-800"
          >
            <KeyCell>{k}</KeyCell>
            <ActionCell a={row.a} />
            <ActionCell a={row.b} />
          </div>
        );
      })}
    </div>
  );
}

function HeadCell({
  children,
  className,
}: {
  children: React.ReactNode;
  className?: string;
}) {
  return (
    <div className={`bg-white px-2 py-1.5 dark:bg-neutral-900 ${className ?? ''}`}>
      {children}
    </div>
  );
}

function KeyCell({ children }: { children: React.ReactNode }) {
  return (
    <div className="col-span-1 bg-white px-2 py-2 font-medium capitalize dark:bg-neutral-900">
      {children}
    </div>
  );
}

function ActionCell({ a }: { a: ActionBreakdown }) {
  const keys: (keyof ActionBreakdown)[] = ['fold', 'check', 'call', 'raise'];
  return (
    <div className="col-span-4 grid grid-cols-4 divide-x divide-neutral-200 bg-white text-center tabular-num dark:divide-neutral-800 dark:bg-neutral-900">
      {keys.map((k) => (
        <div key={k} className="px-2 py-2">
          <div className="text-[10px] uppercase text-neutral-400">{k}</div>
          <div className="text-sm font-medium">{a[k]}</div>
        </div>
      ))}
    </div>
  );
}
