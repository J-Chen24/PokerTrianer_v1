import type { TrainingDecisionRecord } from './session';

export interface SessionSummary {
  totalDecisions: number;
  reasonableDecisions: number;
  reasonableRate: number;
  premiumCount: number;
  strongCount: number;
  mediumCount: number;
  weakCount: number;
  topConcept: string | null;
  wetBoardDecisions: number;
  dryBoardDecisions: number;
}

export function summarize(decisions: TrainingDecisionRecord[]): SessionSummary {
  const totalDecisions = decisions.length;
  const reasonable = decisions.filter((d) => d.feedback.isBroadlyReasonable).length;
  const reasonableRate = totalDecisions === 0 ? 0 : reasonable / totalDecisions;

  let premium = 0;
  let strong = 0;
  let medium = 0;
  let weak = 0;
  const conceptFreq = new Map<string, number>();
  let wetBoards = 0;
  let dryBoards = 0;

  for (const d of decisions) {
    switch (d.feedback.handStrength) {
      case 'premium':
        premium += 1;
        break;
      case 'strong':
        strong += 1;
        break;
      case 'medium':
        medium += 1;
        break;
      case 'weak':
        weak += 1;
        break;
    }
    const concept = d.feedback.coachingConcept.decisionTheme;
    conceptFreq.set(concept, (conceptFreq.get(concept) ?? 0) + 1);
    if (d.feedback.boardTexture.category === 'wet') wetBoards += 1;
    if (d.feedback.boardTexture.category === 'dry') dryBoards += 1;
  }

  let topConcept: string | null = null;
  let topCount = 0;
  for (const [concept, count] of conceptFreq.entries()) {
    if (count > topCount) {
      topConcept = concept;
      topCount = count;
    }
  }

  return {
    totalDecisions,
    reasonableDecisions: reasonable,
    reasonableRate,
    premiumCount: premium,
    strongCount: strong,
    mediumCount: medium,
    weakCount: weak,
    topConcept,
    wetBoardDecisions: wetBoards,
    dryBoardDecisions: dryBoards,
  };
}
