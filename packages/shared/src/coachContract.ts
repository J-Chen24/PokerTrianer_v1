import { z } from 'zod';

import { playerActionSchema } from './actions';
import { decisionSpotSchema } from './spots';

export const COACH_ANALYSIS_SOURCES = [
  'localHeuristic',
  'remoteBackend',
  'queuedForRemote',
] as const;
export type CoachAnalysisSource = (typeof COACH_ANALYSIS_SOURCES)[number];

export function coachAnalysisSourceTitle(s: CoachAnalysisSource): string {
  switch (s) {
    case 'localHeuristic':
      return 'Local heuristic';
    case 'remoteBackend':
      return 'Remote backend';
    case 'queuedForRemote':
      return 'Queued for remote analysis';
  }
}

export const HAND_STRENGTH_TIERS = ['weak', 'medium', 'strong', 'premium'] as const;
export type HandStrengthTier = (typeof HAND_STRENGTH_TIERS)[number];

export function handStrengthTitle(t: HandStrengthTier): string {
  return t.charAt(0).toUpperCase() + t.slice(1);
}

export const RECOMMENDATION_CONFIDENCES = ['low', 'moderate', 'high'] as const;
export type RecommendationConfidence = (typeof RECOMMENDATION_CONFIDENCES)[number];

export function recommendationConfidenceLabel(c: RecommendationConfidence): string {
  switch (c) {
    case 'low':
      return 'Low \u2014 rough read, several factors conflict';
    case 'moderate':
      return 'Moderate \u2014 simple training heuristic fits okay';
    case 'high':
      return 'High \u2014 clear spot for this crude model';
  }
}

export const DRAW_POTENTIALS = ['none', 'weak', 'solid'] as const;
export type DrawPotential = (typeof DRAW_POTENTIALS)[number];

export function drawPotentialTitle(d: DrawPotential): string {
  switch (d) {
    case 'none':
      return 'No notable draw';
    case 'weak':
      return 'Some draw (rough)';
    case 'solid':
      return 'Solid draw (rough)';
  }
}

export const BOARD_TEXTURE_CATEGORIES = ['preflop', 'dry', 'semiWet', 'wet'] as const;
export type BoardTextureCategory = (typeof BOARD_TEXTURE_CATEGORIES)[number];

export function boardTextureCategoryTitle(c: BoardTextureCategory): string {
  switch (c) {
    case 'preflop':
      return 'Preflop (no board texture)';
    case 'dry':
      return 'Dry';
    case 'semiWet':
      return 'Semi-wet';
    case 'wet':
      return 'Wet';
  }
}

export const boardTextureProfileSchema = z.object({
  category: z.enum(BOARD_TEXTURE_CATEGORIES),
  isPaired: z.boolean(),
  isMonotone: z.boolean(),
  isCoordinated: z.boolean(),
});
export type BoardTextureProfile = z.infer<typeof boardTextureProfileSchema>;

export const COACHING_HAND_ROLES = [
  'premiumValue',
  'strongValue',
  'marginalShowdown',
  'speculativeContinue',
  'drawDrivenContinue',
  'bluffCatcher',
  'air',
] as const;
export type CoachingHandRole = (typeof COACHING_HAND_ROLES)[number];

export function coachingHandRoleTitle(r: CoachingHandRole): string {
  switch (r) {
    case 'premiumValue':
      return 'Premium value';
    case 'strongValue':
      return 'Strong value';
    case 'marginalShowdown':
      return 'Marginal showdown value';
    case 'speculativeContinue':
      return 'Speculative continue';
    case 'drawDrivenContinue':
      return 'Draw-driven continue';
    case 'bluffCatcher':
      return 'Bluff-catcher';
    case 'air':
      return 'Air / low showdown value';
  }
}

export const COACHING_DECISION_THEMES = [
  'valuePressure',
  'leveragePressure',
  'priceDrivenContinue',
  'potControl',
  'bluffCatchDiscipline',
  'preflopDefense',
  'disciplinedRelease',
] as const;
export type CoachingDecisionTheme = (typeof COACHING_DECISION_THEMES)[number];

export function coachingDecisionThemeTitle(t: CoachingDecisionTheme): string {
  switch (t) {
    case 'valuePressure':
      return 'Value pressure';
    case 'leveragePressure':
      return 'Leverage pressure';
    case 'priceDrivenContinue':
      return 'Price-driven continue';
    case 'potControl':
      return 'Pot control';
    case 'bluffCatchDiscipline':
      return 'Bluff-catch discipline';
    case 'preflopDefense':
      return 'Preflop defense';
    case 'disciplinedRelease':
      return 'Disciplined release';
  }
}

export const coachingConceptSnapshotSchema = z.object({
  handRole: z.enum(COACHING_HAND_ROLES),
  decisionTheme: z.enum(COACHING_DECISION_THEMES),
  planHint: z.string(),
  caution: z.string().nullable().default(null),
});
export type CoachingConceptSnapshot = z.infer<typeof coachingConceptSnapshotSchema>;

export const trainingFeedbackSchema = z.object({
  potOdds: z.number(),
  handStrength: z.enum(HAND_STRENGTH_TIERS),
  recommendedAction: z.enum(['fold', 'check', 'call', 'raise']),
  isBroadlyReasonable: z.boolean(),
  educationalNote: z.string(),
  reasoning: z.string(),
  boardTexture: boardTextureProfileSchema,
  drawPotential: z.enum(DRAW_POTENTIALS),
  recommendationConfidence: z.enum(RECOMMENDATION_CONFIDENCES),
  keyReasons: z.array(z.string()).default([]),
  coachingSummary: z.string().default(''),
  coachingConcept: coachingConceptSnapshotSchema,
});
export type TrainingFeedback = z.infer<typeof trainingFeedbackSchema>;

export const coachAnalysisMetadataSchema = z.object({
  source: z.enum(COACH_ANALYSIS_SOURCES),
  engineVersion: z.string(),
  analyzedAt: z.string(),
});
export type CoachAnalysisMetadata = z.infer<typeof coachAnalysisMetadataSchema>;

export const coachAnalysisResponseSchema = z.object({
  feedback: trainingFeedbackSchema,
  metadata: coachAnalysisMetadataSchema,
});
export type CoachAnalysisResponse = z.infer<typeof coachAnalysisResponseSchema>;

export const coachSpotAnalysisRequestSchema = z.object({
  id: z.string(),
  createdAt: z.string(),
  spot: decisionSpotSchema,
  selectedAction: playerActionSchema.nullable().default(null),
});
export type CoachSpotAnalysisRequest = z.infer<typeof coachSpotAnalysisRequestSchema>;

export const PREFLOP_DEFAULT_BOARD: BoardTextureProfile = {
  category: 'preflop',
  isPaired: false,
  isMonotone: false,
  isCoordinated: false,
};

export function boardTextureSummaryLine(t: BoardTextureProfile): string {
  if (t.category === 'preflop') return boardTextureCategoryTitle(t.category);
  const tags = [boardTextureCategoryTitle(t.category).toLowerCase()];
  if (t.isPaired) tags.push('paired board');
  if (t.isMonotone) tags.push('monotone');
  if (t.isCoordinated) tags.push('coordinated');
  return tags.join(' \u2022 ');
}
