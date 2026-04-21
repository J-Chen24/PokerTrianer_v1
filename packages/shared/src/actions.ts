import { z } from 'zod';

export const ACTION_TYPES = ['fold', 'check', 'call', 'raise'] as const;
export type ActionType = (typeof ACTION_TYPES)[number];

export function actionTypeTitle(t: ActionType): string {
  return t.charAt(0).toUpperCase() + t.slice(1);
}

export const playerActionSchema = z.object({
  type: z.enum(ACTION_TYPES),
  amount: z.number().int().nonnegative(),
});

export type PlayerAction = z.infer<typeof playerActionSchema>;

export const FOLD: PlayerAction = { type: 'fold', amount: 0 };
export const CHECK: PlayerAction = { type: 'check', amount: 0 };

export interface LegalActions {
  canFold: boolean;
  canCheck: boolean;
  canCall: boolean;
  canRaise: boolean;
  minimumRaiseTotal: number | null;
}
