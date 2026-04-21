import { z } from 'zod';

import { playerActionSchema } from './actions';
import { cardSchema } from './cards';
import { positionSchema, streetSchema } from './positions';
import { decisionSpotSchema } from './spots';

export const SANDBOX_AGENT_STYLES = ['careful', 'balanced', 'splashy'] as const;
export type SandboxAgentStyle = (typeof SANDBOX_AGENT_STYLES)[number];

export function sandboxAgentStyleTitle(s: SandboxAgentStyle): string {
  switch (s) {
    case 'careful':
      return 'Careful Agent';
    case 'balanced':
      return 'Balanced Agent';
    case 'splashy':
      return 'Splashy Agent';
  }
}

export const RECORDED_HAND_ACTORS = ['hero', 'villain', 'system'] as const;
export type RecordedHandActor = (typeof RECORDED_HAND_ACTORS)[number];

export const RECORDED_HAND_END_REASONS = [
  'heroFolded',
  'villainFolded',
  'showdown',
  'handExpired',
] as const;
export type RecordedHandEndReason = (typeof RECORDED_HAND_END_REASONS)[number];

export function endReasonTitle(r: RecordedHandEndReason): string {
  switch (r) {
    case 'heroFolded':
      return 'Hero folded';
    case 'villainFolded':
      return 'Villain folded';
    case 'showdown':
      return 'Showdown';
    case 'handExpired':
      return 'Hand expired';
  }
}

export const recordedHandActionEventSchema = z.object({
  id: z.string(),
  actor: z.enum(RECORDED_HAND_ACTORS),
  street: streetSchema,
  action: playerActionSchema,
  potSizeAfterAction: z.number().int().nonnegative(),
  note: z.string().nullable().default(null),
});
export type RecordedHandActionEvent = z.infer<typeof recordedHandActionEventSchema>;

export const recordedHeroDecisionPointSchema = z.object({
  id: z.string(),
  recordedHandId: z.string(),
  decisionIndex: z.number().int().nonnegative(),
  spot: decisionSpotSchema,
  selectedAction: playerActionSchema,
  street: streetSchema,
  actionOrderIndex: z.number().int().nonnegative(),
  timestamp: z.string(),
});
export type RecordedHeroDecisionPoint = z.infer<typeof recordedHeroDecisionPointSchema>;

export const recordedHandSchema = z.object({
  id: z.string(),
  createdAt: z.string(),
  completedAt: z.string(),
  heroCards: z.array(cardSchema).length(2),
  villainCards: z.array(cardSchema).length(2),
  boardRunout: z.array(cardSchema).max(5),
  heroPosition: positionSchema,
  opponentStyle: z.enum(SANDBOX_AGENT_STYLES),
  startingStack: z.number().int().nonnegative(),
  finalPotSize: z.number().int().nonnegative(),
  endReason: z.enum(RECORDED_HAND_END_REASONS),
  resultSummary: z.string(),
  actions: z.array(recordedHandActionEventSchema),
  heroDecisionPoints: z.array(recordedHeroDecisionPointSchema).default([]),
});
export type RecordedHand = z.infer<typeof recordedHandSchema>;

export const coachHandUploadRequestSchema = z.object({
  id: z.string(),
  payloadVersion: z.string().default('coach-hand-v1'),
  createdAt: z.string(),
  hand: recordedHandSchema,
});
export type CoachHandUploadRequest = z.infer<typeof coachHandUploadRequestSchema>;

export const OFFLINE_QUEUE_STATES = ['pending', 'uploaded', 'failed'] as const;
export type OfflineQueueState = (typeof OFFLINE_QUEUE_STATES)[number];

export const offlineAnalysisQueueItemSchema = z.object({
  id: z.string(),
  createdAt: z.string(),
  hand: recordedHandSchema,
  state: z.enum(OFFLINE_QUEUE_STATES).default('pending'),
  lastAttemptAt: z.string().nullable().default(null),
  failureCount: z.number().int().nonnegative().default(0),
});
export type OfflineAnalysisQueueItem = z.infer<typeof offlineAnalysisQueueItemSchema>;
