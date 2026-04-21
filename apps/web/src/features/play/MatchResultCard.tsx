'use client';

import type { ServerMessage } from '@pokertrainer/shared';

type Placement = Extract<ServerMessage, { type: 'matchEnd' }>['placements'][number];

export function MatchResultCard({
  placements,
  onRematch,
}: {
  placements: Placement[];
  onRematch: () => void;
}) {
  return (
    <div className="overflow-hidden rounded-xl border border-neutral-200 bg-white dark:border-neutral-800 dark:bg-neutral-900">
      <div className="flex items-center justify-between border-b border-neutral-200 px-4 py-3 dark:border-neutral-800">
        <div>
          <p className="text-sm font-semibold">Match complete</p>
          <p className="text-xs text-neutral-500 dark:text-neutral-400">
            Heuristic PlayScore + placement drove the rating change.
          </p>
        </div>
        <button
          type="button"
          onClick={onRematch}
          className="inline-flex h-9 items-center rounded-lg bg-neutral-900 px-4 text-sm font-medium text-white hover:bg-neutral-800 dark:bg-neutral-100 dark:text-neutral-900 dark:hover:bg-neutral-200"
        >
          Queue again
        </button>
      </div>

      <table className="w-full text-sm">
        <thead className="bg-neutral-50 text-[11px] uppercase tracking-wide text-neutral-500 dark:bg-neutral-900">
          <tr>
            <th className="px-3 py-2 text-left">#</th>
            <th className="px-3 py-2 text-left">Player</th>
            <th className="px-3 py-2 text-right">MMR</th>
            <th className="px-3 py-2 text-right">\u0394</th>
            <th className="px-3 py-2 text-right">PlayScore</th>
          </tr>
        </thead>
        <tbody className="divide-y divide-neutral-200 dark:divide-neutral-800">
          {placements.map((p) => {
            const delta = p.mmrAfter - p.mmrBefore;
            return (
              <tr key={p.userId}>
                <td className="px-3 py-2 tabular-num">{p.placement}</td>
                <td className="px-3 py-2">
                  <span className="font-medium">{p.userId}</span>
                  <span className="ml-2 text-xs text-neutral-500">{p.rankAfter}</span>
                </td>
                <td className="px-3 py-2 text-right tabular-num">{p.mmrAfter}</td>
                <td
                  className={
                    delta > 0
                      ? 'px-3 py-2 text-right tabular-num text-emerald-600'
                      : delta < 0
                        ? 'px-3 py-2 text-right tabular-num text-red-600'
                        : 'px-3 py-2 text-right tabular-num text-neutral-500'
                  }
                >
                  {delta > 0 ? `+${delta}` : delta}
                </td>
                <td className="px-3 py-2 text-right tabular-num">{p.dqs}</td>
              </tr>
            );
          })}
        </tbody>
      </table>
    </div>
  );
}
