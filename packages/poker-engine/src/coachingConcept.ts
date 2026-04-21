import type {
  ActionType,
  BoardTextureProfile,
  CoachingConceptSnapshot,
  CoachingDecisionTheme,
  CoachingHandRole,
  DecisionSpot,
  DrawPotential,
  HandStrengthTier,
} from '@pokertrainer/shared';
import {
  boardTextureCategoryTitle,
  isLatePosition,
} from '@pokertrainer/shared';

export function buildCoachingConcept(args: {
  spot: DecisionSpot;
  handStrength: HandStrengthTier;
  drawPotential: DrawPotential;
  boardTexture: BoardTextureProfile;
  potOdds: number;
  recommendedAction: ActionType;
}): CoachingConceptSnapshot {
  const handRole = classifyHandRole(args.spot, args.handStrength, args.drawPotential);
  const decisionTheme = classifyTheme(args.spot, handRole, args.recommendedAction);
  return {
    handRole,
    decisionTheme,
    planHint: planHint(args.spot, args.boardTexture, handRole, decisionTheme),
    caution: caution(
      args.spot,
      args.handStrength,
      args.boardTexture,
      args.potOdds,
      decisionTheme,
    ),
  };
}

function classifyHandRole(
  spot: DecisionSpot,
  strength: HandStrengthTier,
  draw: DrawPotential,
): CoachingHandRole {
  if (spot.scenarioType === 'bluffCatch' && spot.street !== 'preflop' && strength !== 'weak') {
    return 'bluffCatcher';
  }
  switch (strength) {
    case 'premium':
      return 'premiumValue';
    case 'strong':
      return 'strongValue';
    case 'medium':
      if (draw === 'solid') return 'drawDrivenContinue';
      if (spot.street === 'preflop' || draw === 'weak') return 'speculativeContinue';
      return 'marginalShowdown';
    case 'weak':
      if (draw === 'solid') return 'drawDrivenContinue';
      if (draw === 'weak') return 'speculativeContinue';
      return 'air';
  }
}

function classifyTheme(
  spot: DecisionSpot,
  handRole: CoachingHandRole,
  rec: ActionType,
): CoachingDecisionTheme {
  if (spot.scenarioType === 'bluffCatch') {
    return rec === 'fold' ? 'disciplinedRelease' : 'bluffCatchDiscipline';
  }
  if (
    spot.street === 'preflop' &&
    spot.scenarioType === 'preflopFacingRaise' &&
    rec === 'call'
  ) {
    return 'preflopDefense';
  }
  switch (rec) {
    case 'raise':
      if (handRole === 'premiumValue' || handRole === 'strongValue') return 'valuePressure';
      return 'leveragePressure';
    case 'call':
      return 'priceDrivenContinue';
    case 'check':
      return 'potControl';
    case 'fold':
      return 'disciplinedRelease';
  }
}

function planHint(
  spot: DecisionSpot,
  boardTexture: BoardTextureProfile,
  handRole: CoachingHandRole,
  theme: CoachingDecisionTheme,
): string {
  const texture =
    boardTexture.category === 'preflop'
      ? 'preflop'
      : boardTextureCategoryTitle(boardTexture.category).toLowerCase();
  switch (theme) {
    case 'valuePressure':
      return `Treat this as a value hand and keep weaker continues in. On ${texture} texture, pressure matters more than trapping in this training model.`;
    case 'leveragePressure':
      return 'If you apply pressure, the story is fold equity and leverage rather than pure showdown value. Do not confuse that with exact solver aggression.';
    case 'priceDrivenContinue':
      return 'Continue because the price and hand role line up, then stay disciplined on later streets instead of auto-escalating the pot.';
    case 'potControl':
      return 'Realize equity without inflating the pot. This hand class wants cleaner future cards more than immediate maximum pressure.';
    case 'bluffCatchDiscipline':
      return 'Think of this as a bluff-catch decision, not a value spot. Call when the price makes sense and avoid inventing thin raises.';
    case 'preflopDefense':
      return 'This is a continue candidate against preflop pressure, but not a mandatory stack-off hand in this trainer.';
    case 'disciplinedRelease':
      if (handRole === 'air') {
        return 'With little showdown value and no strong draw story, preserving chips is the cleaner line.';
      }
      return 'The current heuristic does not see enough strength or price to continue profitably, so discipline matters more than curiosity.';
  }
}

function caution(
  spot: DecisionSpot,
  strength: HandStrengthTier,
  boardTexture: BoardTextureProfile,
  potOdds: number,
  theme: CoachingDecisionTheme,
): string | null {
  if (spot.scenarioType === 'bluffCatch' && potOdds > 0.3) {
    return 'This bluff-catch is not cheap, so over-calling becomes an easy leak.';
  }
  if (boardTexture.category === 'wet' && (strength === 'medium' || strength === 'weak')) {
    return 'Wet boards increase volatility, so medium-strength continues carry more downside than they first appear.';
  }
  if (spot.street !== 'preflop' && potOdds >= 0.4 && theme !== 'disciplinedRelease') {
    return 'The price is steep here, so even a continue-approved line is thinner than a standard cheap peel.';
  }
  if (
    spot.street === 'preflop' &&
    !isLatePosition(spot.heroPosition) &&
    theme === 'preflopDefense'
  ) {
    return 'Out-of-position preflop continues realize equity worse, so defend with more discipline than the cards alone suggest.';
  }
  return null;
}
