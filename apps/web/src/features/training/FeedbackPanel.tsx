'use client';

import { CheckCircle2, AlertTriangle, ChevronDown, ChevronUp } from 'lucide-react';
import { useState } from 'react';

import { cn } from '@/lib/cn';

import {
  actionTypeTitle,
  boardTextureSummaryLine,
  coachingDecisionThemeTitle,
  coachingHandRoleTitle,
  drawPotentialTitle,
  handStrengthTitle,
  recommendationConfidenceLabel,
} from '@pokertrainer/shared';
import type { TrainingDecisionRecord } from '@pokertrainer/training-core';


export function FeedbackPanel({
  record,
  onNext,
}: {
  record: TrainingDecisionRecord;
  onNext: () => void;
}) {
  const [expanded, setExpanded] = useState(false);
  const { feedback, action } = record;
  const pct = Math.round(feedback.potOdds * 100);
  const reasonable = feedback.isBroadlyReasonable;
  const Icon = reasonable ? CheckCircle2 : AlertTriangle;

  return (
    <div className="overflow-hidden rounded-xl border border-neutral-200 bg-white dark:border-neutral-800 dark:bg-neutral-900">
      <div className="flex items-center gap-3 border-b border-neutral-200 px-4 py-3 dark:border-neutral-800">
        <Icon
          size={18}
          className={reasonable ? 'text-emerald-600' : 'text-amber-500'}
        />
        <div className="flex-1">
          <p className="text-sm font-medium">
            {reasonable ? 'Broadly reasonable' : 'Worth reviewing'}
          </p>
          <p className="text-xs text-neutral-500 dark:text-neutral-400">
            You {actionTypeTitle(action.type)}
            {action.amount > 0 ? ` ${action.amount}` : ''} · heuristic suggests{' '}
            <span className="font-medium text-neutral-900 dark:text-neutral-100">
              {actionTypeTitle(feedback.recommendedAction)}
            </span>
          </p>
        </div>
        <button
          type="button"
          onClick={onNext}
          className="inline-flex h-9 items-center rounded-lg bg-neutral-900 px-4 text-sm font-medium text-white hover:bg-neutral-800 dark:bg-neutral-100 dark:text-neutral-900 dark:hover:bg-neutral-200"
        >
          Next
        </button>
      </div>

      <div className="grid grid-cols-4 divide-x divide-neutral-200 text-center text-sm dark:divide-neutral-800">
        <Stat label="Pot odds" value={`${pct}%`} />
        <Stat label="Strength" value={handStrengthTitle(feedback.handStrength)} />
        <Stat label="Draw" value={drawPotentialShort(feedback.drawPotential)} />
        <Stat
          label="Confidence"
          value={feedback.recommendationConfidence}
          tone={
            feedback.recommendationConfidence === 'high'
              ? 'good'
              : feedback.recommendationConfidence === 'low'
                ? 'warn'
                : 'neutral'
          }
        />
      </div>

      <div className="px-4 py-3 text-sm text-neutral-700 dark:text-neutral-300">
        <p>{feedback.coachingSummary}</p>
      </div>

      <button
        type="button"
        onClick={() => setExpanded((v) => !v)}
        className="flex w-full items-center justify-between border-t border-neutral-200 px-4 py-2.5 text-xs text-neutral-500 hover:bg-neutral-50 dark:border-neutral-800 dark:hover:bg-neutral-800"
      >
        <span>{expanded ? 'Hide details' : 'Show details'}</span>
        {expanded ? <ChevronUp size={14} /> : <ChevronDown size={14} />}
      </button>

      {expanded ? (
        <div className="space-y-4 border-t border-neutral-200 px-4 py-3 text-sm dark:border-neutral-800">
          <dl className="grid grid-cols-2 gap-x-4 gap-y-2">
            <DetailRow label="Board texture">
              {boardTextureSummaryLine(feedback.boardTexture)}
            </DetailRow>
            <DetailRow label="Draw potential">
              {drawPotentialTitle(feedback.drawPotential)}
            </DetailRow>
            <DetailRow label="Hand role">
              {coachingHandRoleTitle(feedback.coachingConcept.handRole)}
            </DetailRow>
            <DetailRow label="Decision theme">
              {coachingDecisionThemeTitle(feedback.coachingConcept.decisionTheme)}
            </DetailRow>
          </dl>

          {feedback.keyReasons.length > 0 ? (
            <div>
              <p className="mb-1 text-[11px] font-semibold uppercase tracking-wide text-neutral-500">
                Key reasons
              </p>
              <ul className="list-inside list-disc space-y-1 text-neutral-700 dark:text-neutral-300">
                {feedback.keyReasons.map((r) => (
                  <li key={r}>{r}</li>
                ))}
              </ul>
            </div>
          ) : null}

          <p className="italic text-neutral-500 dark:text-neutral-400">
            {feedback.educationalNote}
          </p>
          <p className="text-[11px] text-neutral-500 dark:text-neutral-500">
            {recommendationConfidenceLabel(feedback.recommendationConfidence)}
          </p>
        </div>
      ) : null}
    </div>
  );
}

function drawPotentialShort(d: 'none' | 'weak' | 'solid'): string {
  if (d === 'none') return '—';
  return d.charAt(0).toUpperCase() + d.slice(1);
}

function Stat({
  label,
  value,
  tone = 'neutral',
}: {
  label: string;
  value: React.ReactNode;
  tone?: 'good' | 'warn' | 'neutral';
}) {
  return (
    <div className="flex flex-col gap-0.5 px-2 py-3">
      <span className="text-[11px] uppercase tracking-wide text-neutral-400">{label}</span>
      <span
        className={cn(
          'tabular-num font-medium',
          tone === 'good'
            ? 'text-emerald-700 dark:text-emerald-400'
            : tone === 'warn'
              ? 'text-amber-700 dark:text-amber-400'
              : 'text-neutral-900 dark:text-neutral-100',
        )}
      >
        {value}
      </span>
    </div>
  );
}

function DetailRow({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <div className="flex flex-col">
      <dt className="text-[11px] uppercase tracking-wide text-neutral-400">{label}</dt>
      <dd className="text-neutral-900 dark:text-neutral-100">{children}</dd>
    </div>
  );
}
