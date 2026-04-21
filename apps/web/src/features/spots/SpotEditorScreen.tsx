'use client';

import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useEffect, useMemo, useState } from 'react';

import { PageTitle } from '@/components/layout/PageTitle';
import { CardGlyph } from '@/components/ui/CardGlyph';
import { customSpotStore } from '@/lib/customSpotStore';

import {
  POSITIONS,
  SPOT_DIFFICULTIES,
  SPOT_SCENARIOS,
  STREETS,
  type DecisionSpot,
  type Position,
  type SpotDifficulty,
  type SpotScenarioType,
  type Street,
} from '@pokertrainer/shared';
import {
  parseCardList,
  validateDecisionSpot,
  type DecisionSpotValidationIssue,
} from '@pokertrainer/training-core';

interface DraftState {
  heroCardsText: string;
  communityCardsText: string;
  potSize: number;
  effectiveStack: number;
  heroPosition: Position;
  street: Street;
  scenarioType: SpotScenarioType;
  difficulty: SpotDifficulty;
  amountToCall: number;
  minimumRaiseTotal: number | null;
}

const INITIAL_DRAFT: DraftState = {
  heroCardsText: '',
  communityCardsText: '',
  potSize: 15,
  effectiveStack: 180,
  heroPosition: 'BTN',
  street: 'preflop',
  scenarioType: 'preflopFacingRaise',
  difficulty: 'easy',
  amountToCall: 9,
  minimumRaiseTotal: 24,
};

export function SpotEditorScreen({
  mode,
  id,
}: {
  mode: 'create' | 'edit';
  id?: string;
}) {
  const router = useRouter();
  const [draft, setDraft] = useState<DraftState>(INITIAL_DRAFT);
  const [loaded, setLoaded] = useState(mode === 'create');

  useEffect(() => {
    if (mode !== 'edit' || !id) return;
    customSpotStore.get(id).then((e) => {
      if (!e) return;
      setDraft({
        heroCardsText: formatCards(e.spot.heroCards),
        communityCardsText: formatCards(e.spot.communityCards),
        potSize: e.spot.potSize,
        effectiveStack: e.spot.effectiveStack,
        heroPosition: e.spot.heroPosition,
        street: e.spot.street,
        scenarioType: e.spot.scenarioType,
        difficulty: e.spot.difficulty,
        amountToCall: e.spot.amountToCall,
        minimumRaiseTotal: e.spot.minimumRaiseTotal,
      });
      setLoaded(true);
    });
  }, [mode, id]);

  const previewSpot: DecisionSpot = useMemo(() => buildSpot(id ?? 'preview', draft), [draft, id]);
  const issues: DecisionSpotValidationIssue[] = useMemo(
    () => validateDecisionSpot(previewSpot),
    [previewSpot],
  );
  const canSave = loaded && issues.length === 0;

  const save = async () => {
    const spot = buildSpot(id ?? crypto.randomUUID(), draft);
    await customSpotStore.put({ id: spot.id, spot, createdAt: new Date().toISOString() });
    router.push('/spots');
  };

  const set = <K extends keyof DraftState>(key: K, value: DraftState[K]) =>
    setDraft((prev) => ({ ...prev, [key]: value }));

  return (
    <div className="space-y-5">
      <PageTitle
        title={mode === 'create' ? 'New spot' : 'Edit spot'}
        subtitle="Write cards as `As Kh Td`. T = ten, A/K/Q/J/T for honors."
      />

      <Section title="Cards">
        <Field label="Hero (2 cards)">
          <input
            value={draft.heroCardsText}
            onChange={(e) => set('heroCardsText', e.target.value)}
            placeholder="As Kh"
            className={inputClass}
          />
        </Field>
        <Field label="Board (0/3/4/5 cards)">
          <input
            value={draft.communityCardsText}
            onChange={(e) => set('communityCardsText', e.target.value)}
            placeholder="Qc 7s 2d"
            className={inputClass}
          />
        </Field>
        <div className="flex flex-wrap gap-2">
          {previewSpot.heroCards.map((c) => (
            <CardGlyph key={`h${c.rank}${c.suit}`} card={c} />
          ))}
          <span className="text-neutral-300">|</span>
          {previewSpot.communityCards.map((c) => (
            <CardGlyph key={`b${c.rank}${c.suit}`} card={c} />
          ))}
        </div>
      </Section>

      <Section title="Context">
        <div className="grid grid-cols-2 gap-3">
          <Field label="Street">
            <select
              value={draft.street}
              onChange={(e) => set('street', e.target.value as Street)}
              className={selectClass}
            >
              {STREETS.map((s) => (
                <option key={s} value={s}>
                  {s}
                </option>
              ))}
            </select>
          </Field>
          <Field label="Position">
            <select
              value={draft.heroPosition}
              onChange={(e) => set('heroPosition', e.target.value as Position)}
              className={selectClass}
            >
              {POSITIONS.map((p) => (
                <option key={p} value={p}>
                  {p}
                </option>
              ))}
            </select>
          </Field>
          <Field label="Scenario">
            <select
              value={draft.scenarioType}
              onChange={(e) => set('scenarioType', e.target.value as SpotScenarioType)}
              className={selectClass}
            >
              {SPOT_SCENARIOS.map((s) => (
                <option key={s} value={s}>
                  {s}
                </option>
              ))}
            </select>
          </Field>
          <Field label="Difficulty">
            <select
              value={draft.difficulty}
              onChange={(e) => set('difficulty', e.target.value as SpotDifficulty)}
              className={selectClass}
            >
              {SPOT_DIFFICULTIES.map((d) => (
                <option key={d} value={d}>
                  {d}
                </option>
              ))}
            </select>
          </Field>
        </div>
      </Section>

      <Section title="Stakes">
        <div className="grid grid-cols-2 gap-3">
          <Field label="Pot">
            <input
              type="number"
              value={draft.potSize}
              min={0}
              onChange={(e) => set('potSize', Number.parseInt(e.target.value, 10) || 0)}
              className={inputClass}
            />
          </Field>
          <Field label="Effective stack">
            <input
              type="number"
              value={draft.effectiveStack}
              min={0}
              onChange={(e) =>
                set('effectiveStack', Number.parseInt(e.target.value, 10) || 0)
              }
              className={inputClass}
            />
          </Field>
          <Field label="To call">
            <input
              type="number"
              value={draft.amountToCall}
              min={0}
              onChange={(e) =>
                set('amountToCall', Number.parseInt(e.target.value, 10) || 0)
              }
              className={inputClass}
            />
          </Field>
          <Field label="Min raise total (blank = none)">
            <input
              type="number"
              value={draft.minimumRaiseTotal ?? ''}
              min={0}
              onChange={(e) => {
                const v = e.target.value.trim();
                set('minimumRaiseTotal', v === '' ? null : Number.parseInt(v, 10));
              }}
              className={inputClass}
            />
          </Field>
        </div>
      </Section>

      {issues.length > 0 ? (
        <ul className="space-y-1 rounded-xl border border-amber-200 bg-amber-50 p-3 text-sm text-amber-800 dark:border-amber-900 dark:bg-amber-950/50 dark:text-amber-300">
          {issues.map((i) => (
            <li key={i.id}>{i.message}</li>
          ))}
        </ul>
      ) : null}

      <div className="flex items-center gap-2">
        <button
          type="button"
          onClick={save}
          disabled={!canSave}
          className="inline-flex h-9 items-center rounded-lg bg-neutral-900 px-4 text-sm font-medium text-white hover:bg-neutral-800 disabled:opacity-40 dark:bg-neutral-100 dark:text-neutral-900 dark:hover:bg-neutral-200"
        >
          Save spot
        </button>
        <Link
          href="/spots"
          className="text-sm text-neutral-600 hover:underline dark:text-neutral-400"
        >
          Cancel
        </Link>
      </div>
    </div>
  );
}

function buildSpot(id: string, d: DraftState): DecisionSpot {
  return {
    id,
    heroCards: parseCardList(d.heroCardsText).slice(0, 2) as DecisionSpot['heroCards'],
    communityCards: parseCardList(d.communityCardsText).slice(0, 5),
    potSize: Math.max(0, d.potSize),
    effectiveStack: Math.max(0, d.effectiveStack),
    heroPosition: d.heroPosition,
    street: d.street,
    scenarioType: d.scenarioType,
    difficulty: d.difficulty,
    source: 'custom',
    amountToCall: Math.max(0, d.amountToCall),
    minimumRaiseTotal: d.minimumRaiseTotal ?? null,
  };
}

function formatCards(cards: DecisionSpot['heroCards'] | DecisionSpot['communityCards']): string {
  return cards
    .map((c) => {
      const rankStr =
        c.rank === 14
          ? 'A'
          : c.rank === 13
            ? 'K'
            : c.rank === 12
              ? 'Q'
              : c.rank === 11
                ? 'J'
                : c.rank === 10
                  ? 'T'
                  : String(c.rank);
      return `${rankStr}${c.suit}`;
    })
    .join(' ');
}

function Section({ title, children }: { title: string; children: React.ReactNode }) {
  return (
    <section className="space-y-2">
      <h2 className="text-sm font-semibold">{title}</h2>
      <div className="space-y-3 rounded-xl border border-neutral-200 bg-white p-4 dark:border-neutral-800 dark:bg-neutral-900">
        {children}
      </div>
    </section>
  );
}

function Field({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <label className="flex flex-col gap-1 text-sm">
      <span className="text-[11px] uppercase tracking-wide text-neutral-500">{label}</span>
      {children}
    </label>
  );
}

const inputClass =
  'h-9 w-full rounded-lg border border-neutral-200 bg-white px-3 text-sm tabular-num focus:outline-none focus:ring-2 focus:ring-neutral-400 dark:border-neutral-700 dark:bg-neutral-950';

const selectClass =
  'h-9 w-full rounded-lg border border-neutral-200 bg-white px-2 text-sm focus:outline-none focus:ring-2 focus:ring-neutral-400 dark:border-neutral-700 dark:bg-neutral-950';
