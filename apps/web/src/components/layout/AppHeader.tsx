import { Spade } from 'lucide-react';
import Link from 'next/link';

export function AppHeader() {
  return (
    <header className="sticky top-0 z-20 flex h-12 items-center justify-between border-b border-neutral-200 bg-white/80 px-4 backdrop-blur supports-[backdrop-filter]:bg-white/60 dark:border-neutral-800 dark:bg-neutral-950/80 dark:supports-[backdrop-filter]:bg-neutral-950/60">
      <Link href="/train" className="flex items-center gap-1.5 font-semibold tracking-tight">
        <Spade size={16} className="text-neutral-900 dark:text-neutral-100" />
        <span>PokerTrainer</span>
      </Link>
      <span className="text-[11px] uppercase tracking-wide text-neutral-500">Heuristic trainer</span>
    </header>
  );
}
