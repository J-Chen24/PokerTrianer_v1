import { cn } from '@/lib/cn';

export function SessionBar({
  index,
  total,
  completed,
  reasonable,
}: {
  index: number;
  total: number;
  completed: number;
  reasonable: number;
}) {
  const progress = total === 0 ? 0 : Math.min((completed / total) * 100, 100);
  const rate = completed === 0 ? null : Math.round((reasonable / completed) * 100);
  return (
    <div className="flex items-center gap-3 rounded-xl border border-neutral-200 bg-white px-4 py-3 dark:border-neutral-800 dark:bg-neutral-900">
      <div className="flex min-w-24 flex-col">
        <span className="text-[11px] uppercase tracking-wide text-neutral-400">Spot</span>
        <span className="tabular-num text-sm font-medium">
          {Math.min(index + 1, Math.max(total, 1))}{' '}
          <span className="text-neutral-400">/ {total}</span>
        </span>
      </div>
      <div className="relative flex-1">
        <div className="h-1.5 w-full overflow-hidden rounded-full bg-neutral-100 dark:bg-neutral-800">
          <div
            className={cn(
              'h-full rounded-full bg-neutral-900 transition-[width] dark:bg-neutral-100',
            )}
            style={{ width: `${progress}%` }}
          />
        </div>
      </div>
      <div className="flex min-w-24 flex-col text-right">
        <span className="text-[11px] uppercase tracking-wide text-neutral-400">PlayScore</span>
        <span className="tabular-num text-sm font-medium">
          {rate == null ? '—' : `${rate}%`}
        </span>
      </div>
    </div>
  );
}
