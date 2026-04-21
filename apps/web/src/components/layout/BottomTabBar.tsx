'use client';

import {
  Dumbbell,
  LineChart,
  BookOpen,
  Library,
  Swords,
  FlaskConical,
} from 'lucide-react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';

import { cn } from '@/lib/cn';

const TABS = [
  { href: '/train', label: 'Training', icon: Dumbbell },
  { href: '/play', label: 'Play', icon: Swords },
  { href: '/simulate', label: 'Simulate', icon: LineChart },
  { href: '/review', label: 'Review', icon: BookOpen },
  { href: '/spots', label: 'Spots', icon: Library },
  { href: '/research', label: 'Research', icon: FlaskConical },
] as const;

export function BottomTabBar() {
  const pathname = usePathname();
  return (
    <nav
      aria-label="Primary"
      className="fixed inset-x-0 bottom-0 z-30 flex justify-center border-t border-neutral-200 bg-white/90 backdrop-blur supports-[backdrop-filter]:bg-white/70 dark:border-neutral-800 dark:bg-neutral-950/90 dark:supports-[backdrop-filter]:bg-neutral-950/70"
    >
      <div className="flex w-full max-w-xl items-stretch px-2 pb-[max(env(safe-area-inset-bottom),0.5rem)] pt-2">
        {TABS.map((tab) => {
          const active = pathname === tab.href || pathname.startsWith(`${tab.href}/`);
          const Icon = tab.icon;
          return (
            <Link
              key={tab.href}
              href={tab.href}
              className={cn(
                'flex flex-1 flex-col items-center gap-0.5 rounded-lg px-1 py-1 text-[11px] transition',
                active
                  ? 'text-blue-600 dark:text-blue-400'
                  : 'text-neutral-500 hover:text-neutral-900 dark:text-neutral-400 dark:hover:text-neutral-100',
              )}
            >
              <Icon size={20} strokeWidth={active ? 2.25 : 1.75} />
              <span className={cn('font-medium', active ? 'font-semibold' : '')}>
                {tab.label}
              </span>
            </Link>
          );
        })}
      </div>
    </nav>
  );
}
