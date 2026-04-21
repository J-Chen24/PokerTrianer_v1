export function PageTitle({ title, subtitle }: { title: string; subtitle?: string }) {
  return (
    <header className="space-y-1">
      <h1 className="text-xl font-semibold tracking-tight">{title}</h1>
      {subtitle ? (
        <p className="text-sm text-neutral-500 dark:text-neutral-400">{subtitle}</p>
      ) : null}
    </header>
  );
}
