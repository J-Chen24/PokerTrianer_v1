import type { BuiltInStrategyProfile } from '@pokertrainer/poker-engine';
import type { ActionType } from '@pokertrainer/shared';

import type { SimulationRunResult } from './runner';

export interface ActionBreakdown {
  fold: number;
  check: number;
  call: number;
  raise: number;
}

export interface ProfileSummary {
  profile: BuiltInStrategyProfile;
  totalDecisions: number;
  reasonableCount: number;
  reasonableRate: number;
  actionBreakdown: ActionBreakdown;
  avgPotOddsPct: number;
  aggressionFactor: number; // raises / (calls + checks)
  byStreet: Record<string, ActionBreakdown>;
  byStrength: Record<string, ActionBreakdown>;
}

export function summarizeRun(run: SimulationRunResult): ProfileSummary {
  const totalDecisions = run.decisions.length;
  const actionBreakdown = emptyAB();
  const byStreet: Record<string, ActionBreakdown> = {};
  const byStrength: Record<string, ActionBreakdown> = {};
  let reasonableCount = 0;
  let potOddsSum = 0;

  for (const d of run.decisions) {
    actionBreakdown[d.agentAction.type] += 1;
    byStreet[d.spotStreet] ??= emptyAB();
    (byStreet[d.spotStreet] as ActionBreakdown)[d.agentAction.type] += 1;
    byStrength[d.handStrength] ??= emptyAB();
    (byStrength[d.handStrength] as ActionBreakdown)[d.agentAction.type] += 1;
    if (d.reasonable) reasonableCount += 1;
    potOddsSum += d.potOddsPct;
  }

  const passiveOrCall = actionBreakdown.check + actionBreakdown.call;
  const aggressionFactor =
    passiveOrCall === 0
      ? actionBreakdown.raise > 0
        ? Number.POSITIVE_INFINITY
        : 0
      : actionBreakdown.raise / passiveOrCall;

  return {
    profile: run.profile,
    totalDecisions,
    reasonableCount,
    reasonableRate: totalDecisions === 0 ? 0 : reasonableCount / totalDecisions,
    actionBreakdown,
    avgPotOddsPct: totalDecisions === 0 ? 0 : potOddsSum / totalDecisions,
    aggressionFactor,
    byStreet,
    byStrength,
  };
}

function emptyAB(): ActionBreakdown {
  return { fold: 0, check: 0, call: 0, raise: 0 };
}

export interface HeadToHeadDiff {
  street: string;
  byStreet: Record<string, { a: ActionBreakdown; b: ActionBreakdown }>;
  byStrength: Record<string, { a: ActionBreakdown; b: ActionBreakdown }>;
}

export function compareSummaries(
  a: ProfileSummary,
  b: ProfileSummary,
): HeadToHeadDiff {
  const streets = new Set([...Object.keys(a.byStreet), ...Object.keys(b.byStreet)]);
  const strengths = new Set([
    ...Object.keys(a.byStrength),
    ...Object.keys(b.byStrength),
  ]);
  const byStreet: Record<string, { a: ActionBreakdown; b: ActionBreakdown }> = {};
  for (const s of streets) {
    byStreet[s] = {
      a: a.byStreet[s] ?? emptyAB(),
      b: b.byStreet[s] ?? emptyAB(),
    };
  }
  const byStrength: Record<string, { a: ActionBreakdown; b: ActionBreakdown }> = {};
  for (const s of strengths) {
    byStrength[s] = {
      a: a.byStrength[s] ?? emptyAB(),
      b: b.byStrength[s] ?? emptyAB(),
    };
  }
  return { street: 'aggregate', byStreet, byStrength };
}

export function actionTypeOrder(): ActionType[] {
  return ['fold', 'check', 'call', 'raise'];
}
