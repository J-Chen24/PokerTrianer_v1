import type { DecisionSpot, LegalActions, PlayerAction } from '@pokertrainer/shared';

export class ActionValidationError extends Error {
  constructor(
    message: string,
    public readonly code:
      | 'actionNotAllowed'
      | 'invalidRaiseAmount'
      | 'raiseExceedsEffectiveStack',
  ) {
    super(message);
    this.name = 'ActionValidationError';
  }
}

export function legalActionsFor(spot: DecisionSpot): LegalActions {
  const canCheck = spot.amountToCall === 0;
  const canCall = spot.amountToCall > 0 && spot.amountToCall <= spot.effectiveStack;
  const canFold = spot.amountToCall > 0;

  const remainingAfterCall = Math.max(spot.effectiveStack - spot.amountToCall, 0);
  const minRaise = spot.minimumRaiseTotal;
  let canRaise = false;
  if (minRaise != null && remainingAfterCall > 0) {
    canRaise = minRaise > spot.amountToCall && minRaise <= spot.effectiveStack;
  }

  return {
    canFold,
    canCheck,
    canCall,
    canRaise,
    minimumRaiseTotal: canRaise ? minRaise ?? null : null,
  };
}

export function validateAction(action: PlayerAction, spot: DecisionSpot): void {
  const legal = legalActionsFor(spot);
  switch (action.type) {
    case 'fold':
      if (!legal.canFold) throw new ActionValidationError('Cannot fold', 'actionNotAllowed');
      return;
    case 'check':
      if (!legal.canCheck) throw new ActionValidationError('Cannot check', 'actionNotAllowed');
      return;
    case 'call':
      if (!legal.canCall || action.amount !== spot.amountToCall) {
        throw new ActionValidationError('Cannot call', 'actionNotAllowed');
      }
      return;
    case 'raise': {
      if (!legal.canRaise) throw new ActionValidationError('Cannot raise', 'actionNotAllowed');
      const minR = legal.minimumRaiseTotal;
      if (minR == null || action.amount < minR) {
        throw new ActionValidationError('Raise below minimum', 'invalidRaiseAmount');
      }
      if (action.amount > spot.effectiveStack) {
        throw new ActionValidationError(
          'Raise exceeds stack',
          'raiseExceedsEffectiveStack',
        );
      }
      return;
    }
  }
}
