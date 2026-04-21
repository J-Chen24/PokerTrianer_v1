import { PageTitle } from './PageTitle';

export function ComingSoon({
  title,
  subtitle,
  notes,
}: {
  title: string;
  subtitle?: string;
  notes?: string[];
}) {
  return (
    <div className="space-y-5">
      <PageTitle title={title} subtitle={subtitle} />
      <div className="flex flex-col items-start gap-3 rounded-xl border border-dashed border-neutral-300 bg-neutral-50 p-6 dark:border-neutral-700 dark:bg-neutral-900">
        <span className="inline-flex h-6 items-center rounded-full bg-neutral-100 px-2 text-[11px] font-medium text-neutral-600 dark:bg-neutral-800 dark:text-neutral-300">
          Coming soon
        </span>
        <p className="text-sm text-neutral-700 dark:text-neutral-300">
          This room is scaffolded and ready to be filled in a later phase.
        </p>
        {notes && notes.length > 0 ? (
          <ul className="mt-1 space-y-1 text-sm text-neutral-600 dark:text-neutral-400">
            {notes.map((n) => (
              <li key={n} className="flex gap-2">
                <span className="text-neutral-400">—</span>
                <span>{n}</span>
              </li>
            ))}
          </ul>
        ) : null}
      </div>
    </div>
  );
}
