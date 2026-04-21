'use client';

import type { BuiltInStrategyProfile } from '@pokertrainer/poker-engine';
import type { StrategyProfileOption } from '@pokertrainer/simulation-core';

export function ProfilePicker({
  label,
  value,
  onChange,
  options,
}: {
  label: string;
  value: BuiltInStrategyProfile;
  onChange: (next: BuiltInStrategyProfile) => void;
  options: StrategyProfileOption[];
}) {
  return (
    <label className="flex flex-col gap-1 text-sm">
      <span className="text-[11px] uppercase tracking-wide text-neutral-500">{label}</span>
      <div className="rounded-xl border border-neutral-200 bg-white p-3 dark:border-neutral-800 dark:bg-neutral-900">
        <select
          value={value}
          onChange={(e) => onChange(e.target.value as BuiltInStrategyProfile)}
          className="w-full bg-transparent text-sm font-medium focus:outline-none"
        >
          {options.map((opt) => (
            <option key={opt.value} value={opt.value}>
              {opt.title}
            </option>
          ))}
        </select>
        <p className="mt-1 text-xs text-neutral-500 dark:text-neutral-400">
          {options.find((o) => o.value === value)?.description}
        </p>
      </div>
    </label>
  );
}
