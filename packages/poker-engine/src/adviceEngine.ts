import type {
  ActionType,
  BoardTextureProfile,
  CoachAnalysisResponse,
  CoachingConceptSnapshot,
  DecisionSpot,
  DrawPotential,
  HandStrengthTier,
  LegalActions,
  PlayerAction,
  RecommendationConfidence,
  TrainingFeedback,
} from '@pokertrainer/shared';
import {
  actionTypeTitle,
  boardTextureCategoryTitle,
  boardTextureSummaryLine,
  isLatePosition,
  spotScenarioTitle,
  streetTitle,
} from '@pokertrainer/shared';

import { legalActionsFor } from './actionValidator';
import { classifyBoardTexture } from './boardTexture';
import { buildCoachingConcept } from './coachingConcept';
import { estimateDrawPotential, estimateHandStrength } from './handStrength';
import { potOddsToCall } from './potOdds';

export const ADVICE_ENGINE_VERSION = 'heuristic-v2.0.0';

export function analyzeSpot(
  spot: DecisionSpot,
  chosenAction: PlayerAction | null = null,
): TrainingFeedback {
  const potOdds = potOddsToCall(spot.amountToCall, spot.potSize);
  const handStrength = estimateHandStrength(spot);
  const drawPotential = estimateDrawPotential(spot);
  const boardTexture = classifyBoardTexture(spot.communityCards);
  const legal = legalActionsFor(spot);
  const recommendedAction = recommendAction({
    spot,
    potOdds,
    handStrength,
    drawPotential,
    boardTexture,
    legal,
  });
  const recommendationConfidence = computeConfidence({
    spot,
    potOdds,
    handStrength,
    drawPotential,
    boardTexture,
    recommendedAction,
  });
  const coachingConcept = buildCoachingConcept({
    spot,
    handStrength,
    drawPotential,
    boardTexture,
    potOdds,
    recommendedAction,
  });

  const keyReasons = buildKeyReasons({
    spot,
    potOdds,
    handStrength,
    drawPotential,
    boardTexture,
    recommendedAction,
    coachingConcept,
  });
  const coachingSummary = buildCoachingSummary({
    spot,
    recommendedAction,
    handStrength,
    boardTexture,
    potOdds,
    drawPotential,
    coachingConcept,
  });
  const isBroadlyReasonable = evaluateBroadlyReasonable({
    userAction: chosenAction?.type ?? null,
    recommendedAction,
    spot,
    potOdds,
    handStrength,
    drawPotential,
    boardTexture,
  });
  const reasoning = buildReasoning({
    spot,
    handStrength,
    potOdds,
    recommendedAction,
    boardTexture,
    drawPotential,
    coachingConcept,
    userAction: chosenAction,
  });
  const educationalNote = buildEducationalNote({
    spot,
    handStrength,
    potOdds,
    recommendedAction,
    boardTexture,
    drawPotential,
    coachingConcept,
  });

  return {
    potOdds,
    handStrength,
    recommendedAction,
    isBroadlyReasonable,
    educationalNote,
    reasoning,
    boardTexture,
    drawPotential,
    recommendationConfidence,
    keyReasons,
    coachingSummary,
    coachingConcept,
  };
}

export function wrapAsResponse(feedback: TrainingFeedback): CoachAnalysisResponse {
  return {
    feedback,
    metadata: {
      source: 'localHeuristic',
      engineVersion: ADVICE_ENGINE_VERSION,
      analyzedAt: new Date().toISOString(),
    },
  };
}

function recommendAction(args: {
  spot: DecisionSpot;
  potOdds: number;
  handStrength: HandStrengthTier;
  drawPotential: DrawPotential;
  boardTexture: BoardTextureProfile;
  legal: LegalActions;
}): ActionType {
  const { spot, potOdds, handStrength, drawPotential, boardTexture, legal } = args;
  const late = isLatePosition(spot.heroPosition);
  let mediumCall = 0.25;
  let strongCall = 0.4;

  switch (boardTexture.category) {
    case 'wet':
      mediumCall -= 0.06;
      strongCall -= 0.04;
      break;
    case 'semiWet':
      mediumCall -= 0.03;
      strongCall -= 0.02;
      break;
    case 'dry':
    case 'preflop':
      break;
  }
  if (boardTexture.isPaired && spot.street !== 'preflop') mediumCall -= 0.03;
  if (late && spot.street !== 'preflop') {
    mediumCall += 0.03;
    strongCall += 0.02;
  }
  if (spot.street !== 'preflop' && spot.amountToCall > 0) {
    const pressure = spot.amountToCall / Math.max(spot.potSize, 1);
    if (pressure >= 0.55) {
      mediumCall -= 0.04;
      strongCall -= 0.03;
    }
  }

  if (drawPotential === 'solid' && legal.canCall && potOdds <= 0.34) {
    if (handStrength === 'weak' || handStrength === 'medium') return 'call';
  }
  if (
    drawPotential === 'weak' &&
    legal.canCall &&
    potOdds <= 0.22 &&
    handStrength === 'medium'
  ) {
    return 'call';
  }

  switch (handStrength) {
    case 'premium':
      if (legal.canRaise) return 'raise';
      if (legal.canCall) return 'call';
      return 'check';
    case 'strong':
      if (legal.canCall && potOdds <= strongCall) return 'call';
      return legal.canCheck ? 'check' : 'fold';
    case 'medium':
      if (legal.canCheck) return 'check';
      if (legal.canCall && potOdds <= mediumCall) return 'call';
      return 'fold';
    case 'weak':
      return legal.canCheck ? 'check' : 'fold';
  }
}

function computeConfidence(args: {
  spot: DecisionSpot;
  potOdds: number;
  handStrength: HandStrengthTier;
  drawPotential: DrawPotential;
  boardTexture: BoardTextureProfile;
  recommendedAction: ActionType;
}): RecommendationConfidence {
  const { spot, potOdds, handStrength, drawPotential, boardTexture, recommendedAction } = args;
  if (
    boardTexture.category === 'wet' &&
    (handStrength === 'medium' || handStrength === 'weak')
  ) {
    return 'low';
  }
  if (spot.amountToCall > 0) {
    const pressure = spot.amountToCall / Math.max(spot.potSize, 1);
    if (pressure >= 0.5 && handStrength !== 'premium') return 'low';
  }
  if (
    handStrength === 'premium' &&
    (recommendedAction === 'raise' || recommendedAction === 'call')
  ) {
    return 'high';
  }
  if (
    handStrength === 'strong' &&
    boardTexture.category === 'dry' &&
    recommendedAction !== 'fold'
  ) {
    return 'high';
  }
  if (drawPotential === 'solid' && recommendedAction === 'call' && potOdds <= 0.3) {
    return 'moderate';
  }
  if (Math.abs(potOdds - 0.25) < 0.02 && handStrength === 'medium') return 'low';
  return 'moderate';
}

function buildKeyReasons(args: {
  spot: DecisionSpot;
  potOdds: number;
  handStrength: HandStrengthTier;
  drawPotential: DrawPotential;
  boardTexture: BoardTextureProfile;
  recommendedAction: ActionType;
  coachingConcept: CoachingConceptSnapshot;
}): string[] {
  const { spot, potOdds, handStrength, drawPotential, boardTexture, recommendedAction, coachingConcept } = args;
  const reasons: string[] = [];
  const pct = Math.round(potOdds * 100);
  reasons.push(`Street: ${streetTitle(spot.street)} \u2014 simple heuristic, not solver output.`);
  reasons.push(`Hand role (rough): ${coachingConcept.handRole.toLowerCase()}.`);
  reasons.push(`Decision theme (rough): ${coachingConcept.decisionTheme.toLowerCase()}.`);

  if (isLatePosition(spot.heroPosition) && spot.street !== 'preflop') {
    reasons.push(
      `Position: ${spot.heroPosition} is relatively favorable for a training model.`,
    );
  }
  if (spot.communityCards.length >= 3) {
    reasons.push(`Board texture (rough): ${boardTextureSummaryLine(boardTexture)}.`);
  }
  reasons.push(`Strength proxy: ${handStrength} hand bucket.`);
  if (potOdds <= 0.22 && spot.amountToCall > 0) {
    reasons.push(`Pot odds to call are about ${pct}% \u2014 often a good price in this toy model.`);
  } else if (potOdds >= 0.38 && spot.amountToCall > 0) {
    reasons.push(
      `Pot odds to call are about ${pct}% \u2014 a steep price without a strong hand or solid draw.`,
    );
  }
  if (drawPotential === 'solid') {
    reasons.push('Draw potential (rough): solid combo or flush/straight draw.');
  } else if (drawPotential === 'weak') {
    reasons.push('Draw potential (rough): some outs, but thinner than an open-ender or four-flush.');
  }
  switch (recommendedAction) {
    case 'raise':
      reasons.push('Action lean: pressure with a premium bucket when raising is allowed.');
      break;
    case 'call':
      reasons.push('Action lean: continue when the price and hand/draw story line up.');
      break;
    case 'check':
      reasons.push('Action lean: keep the pot small without a clear edge.');
      break;
    case 'fold':
      reasons.push('Action lean: avoid paying a bad price with a weak bucket.');
      break;
  }
  if (coachingConcept.caution) reasons.push(`Caution: ${coachingConcept.caution}`);
  return reasons.slice(0, 6);
}

function buildCoachingSummary(args: {
  spot: DecisionSpot;
  recommendedAction: ActionType;
  handStrength: HandStrengthTier;
  boardTexture: BoardTextureProfile;
  potOdds: number;
  drawPotential: DrawPotential;
  coachingConcept: CoachingConceptSnapshot;
}): string {
  const { spot, recommendedAction, handStrength, boardTexture, potOdds, drawPotential, coachingConcept } = args;
  const actionWord = recommendedAction;
  const textureHint =
    spot.communityCards.length < 3
      ? 'Preflop rough read.'
      : `Board looks ${boardTextureCategoryTitle(boardTexture.category).toLowerCase()} for a crude texture tag.`;
  let drawHint: string;
  if (drawPotential === 'solid') drawHint = 'You have a rough solid draw \u2014 price matters a lot.';
  else if (drawPotential === 'weak') drawHint = 'Some draw \u2014 only continue with a decent price.';
  else drawHint = 'No notable draw \u2014 lean on hand strength and pot odds.';
  const pct = Math.round(potOdds * 100);
  const cautionHint = coachingConcept.caution ? ` ${coachingConcept.caution}` : '';
  return `Training heuristic: ${textureHint} ${drawHint} Hand role is ${coachingConcept.handRole.toLowerCase()} and the theme is ${coachingConcept.decisionTheme.toLowerCase()}. With a ${handStrength} proxy and about ${pct}% pot odds, the simple model leans toward ${actionWord}.${cautionHint}`;
}

function evaluateBroadlyReasonable(args: {
  userAction: ActionType | null;
  recommendedAction: ActionType;
  spot: DecisionSpot;
  potOdds: number;
  handStrength: HandStrengthTier;
  drawPotential: DrawPotential;
  boardTexture: BoardTextureProfile;
}): boolean {
  const { userAction, recommendedAction, spot, potOdds, handStrength, drawPotential, boardTexture } = args;
  if (!userAction) return false;
  if (userAction === recommendedAction) return true;

  if (userAction === 'call' && recommendedAction === 'fold') {
    if (drawPotential === 'solid' && potOdds <= 0.34) return true;
    if (drawPotential === 'weak' && potOdds <= 0.2 && handStrength === 'medium') return true;
    if (potOdds <= 0.2 && (handStrength === 'medium' || handStrength === 'strong' || handStrength === 'premium')) {
      return true;
    }
    if (
      isLatePosition(spot.heroPosition) &&
      handStrength === 'medium' &&
      potOdds <= 0.28 &&
      boardTexture.category !== 'wet'
    ) {
      return true;
    }
  }
  if (userAction === 'fold' && recommendedAction === 'call') {
    if (handStrength === 'weak' && drawPotential === 'none' && potOdds >= 0.4) return true;
  }
  if (userAction === 'check' && recommendedAction === 'call') {
    if (handStrength === 'medium' && spot.amountToCall === 0) return true;
  }
  return false;
}

function buildReasoning(args: {
  spot: DecisionSpot;
  handStrength: HandStrengthTier;
  potOdds: number;
  recommendedAction: ActionType;
  boardTexture: BoardTextureProfile;
  drawPotential: DrawPotential;
  coachingConcept: CoachingConceptSnapshot;
  userAction: PlayerAction | null;
}): string {
  const { spot, handStrength, potOdds, recommendedAction, boardTexture, drawPotential, coachingConcept, userAction } = args;
  const pct = Math.round(potOdds * 100);
  const parts: string[] = [];
  parts.push(`${spotScenarioTitle(spot.scenarioType)} spot on ${streetTitle(spot.street)}.`);
  if (spot.communityCards.length >= 3) {
    parts.push(`Board texture tag: ${boardTextureSummaryLine(boardTexture)}.`);
  }
  parts.push(
    `Strength proxy is ${handStrength}; calling needs about ${pct}% equity for pot-odds bookkeeping.`,
  );
  parts.push(`Rough hand role: ${coachingConcept.handRole.toLowerCase()}.`);
  parts.push(`Main decision theme: ${coachingConcept.decisionTheme.toLowerCase()}.`);
  if (drawPotential !== 'none') parts.push(`Draw bucket (rough): ${drawPotential.toLowerCase()}.`);
  if (isLatePosition(spot.heroPosition)) {
    parts.push(
      `Position (${spot.heroPosition}) slightly favors wider continues in this heuristic.`,
    );
  }
  if (coachingConcept.planHint.length > 0) parts.push(`Plan hint: ${coachingConcept.planHint}`);
  const base = parts.join(' ');
  if (!userAction) {
    return `${base} Simple recommendation: ${actionTypeTitle(recommendedAction)} \u2014 training heuristic only.`;
  }
  if (userAction.type === recommendedAction) {
    return `${base} Your action matches the current rough recommendation.`;
  }
  return `${base} The heuristic prefers ${actionTypeTitle(recommendedAction)} over ${actionTypeTitle(userAction.type)} here \u2014 not an exact solver line.`;
}

function buildEducationalNote(args: {
  spot: DecisionSpot;
  handStrength: HandStrengthTier;
  potOdds: number;
  recommendedAction: ActionType;
  boardTexture: BoardTextureProfile;
  drawPotential: DrawPotential;
  coachingConcept: CoachingConceptSnapshot;
}): string {
  const { spot, handStrength, potOdds, recommendedAction, boardTexture, drawPotential, coachingConcept } = args;
  if (coachingConcept.planHint.length > 0) {
    const cautionSuffix = coachingConcept.caution ? ` ${coachingConcept.caution}` : '';
    if (coachingConcept.decisionTheme === 'bluffCatchDiscipline') {
      return `This spot is framed as bluff-catch discipline: ${coachingConcept.planHint}${cautionSuffix}`;
    }
    if (coachingConcept.decisionTheme === 'disciplinedRelease') {
      return `This spot is mostly about disciplined release: ${coachingConcept.planHint}${cautionSuffix}`;
    }
  }
  switch (spot.scenarioType) {
    case 'bluffCatch':
      return 'Bluff-catching is about whether the price and blocker story justify a call \u2014 this app only gives a crude pot-odds + strength proxy.';
    case 'cBetDecision':
      return `C-bet spots mix fold equity and hand strength; the texture tag (${boardTextureCategoryTitle(
        boardTexture.category,
      ).toLowerCase()}) is a rough reminder, not a full solver.`;
    case 'preflopFacingRaise':
      return 'Preflop facing a raise: broadway strength and position nudge the simple model \u2014 not exact ranges.';
    case 'facingBet':
    case 'valueBet':
      break;
  }
  if (boardTexture.category === 'wet' && handStrength !== 'premium') {
    return 'Wet or coordinated boards hit more hands \u2014 the training heuristic leans cautious without a premium bucket.';
  }
  if (recommendedAction === 'call' && potOdds <= 0.3) {
    return 'Pot odds look reasonable in this toy model \u2014 still verify with your own reads; this is not exact EV.';
  }
  if (recommendedAction === 'check' && handStrength === 'medium') {
    return 'Medium strength often prefers pot control on dicey textures \u2014 a teaching simplification, not GTO.';
  }
  if (drawPotential === 'solid') {
    return 'A rough solid draw can justify continuing when the price is right \u2014 always heuristic, not precise equity.';
  }
  if (recommendedAction === 'raise') {
    return 'The model treats this bucket as strong enough to take the betting lead when raises are legal.';
  }
  return 'Use all feedback as a training heuristic \u2014 not solver output or exact optimal play.';
}
