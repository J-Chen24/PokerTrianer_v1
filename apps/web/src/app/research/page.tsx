import { FlaskConical, History, Sliders, Trophy } from 'lucide-react';
import Link from 'next/link';

import { PageTitle } from '@/components/layout/PageTitle';

const ROOMS = [
  {
    href: '/research/benchmarks',
    title: 'Benchmark history',
    description: 'Past simulation runs with summary stats and breakdowns.',
    icon: History,
    phase: 'Phase 10',
  },
  {
    href: '/research/experiments',
    title: 'Experiment presets',
    description: 'Saved strategy + spot pack configurations for reruns.',
    icon: FlaskConical,
    phase: 'Phase 10',
  },
  {
    href: '/research/strategies',
    title: 'Strategy profile editor',
    description: 'Author user-configurable strategy profiles.',
    icon: Sliders,
    phase: 'Phase 11',
  },
  {
    href: '/research/leaderboards',
    title: 'Leaderboards',
    description: 'Ranked ladder with weekly decay.',
    icon: Trophy,
    phase: 'Phase 13',
  },
] as const;

export default function ResearchHomePage() {
  return (
    <div className="space-y-5">
      <PageTitle
        title="Research"
        subtitle="Experimental and long-tail tooling. All rooms scaffolded, bodies filled in later phases."
      />
      <ul className="grid grid-cols-1 gap-3 sm:grid-cols-2">
        {ROOMS.map((room) => {
          const Icon = room.icon;
          return (
            <li key={room.href}>
              <Link
                href={room.href}
                className="flex h-full flex-col gap-2 rounded-xl border border-neutral-200 bg-white p-4 transition hover:border-neutral-300 dark:border-neutral-800 dark:bg-neutral-900 dark:hover:border-neutral-700"
              >
                <div className="flex items-center justify-between">
                  <Icon size={16} className="text-neutral-500" />
                  <span className="text-[10px] uppercase tracking-wide text-neutral-400">
                    {room.phase}
                  </span>
                </div>
                <p className="text-sm font-semibold">{room.title}</p>
                <p className="text-xs text-neutral-500 dark:text-neutral-400">
                  {room.description}
                </p>
              </Link>
            </li>
          );
        })}
      </ul>
    </div>
  );
}
