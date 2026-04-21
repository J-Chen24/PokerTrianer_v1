import type { Card, DecisionSpot, Street } from '@pokertrainer/shared';
import { cardId } from '@pokertrainer/shared';

export interface DecisionSpotValidationIssue {
  id: string;
  message: string;
}

export function boardCardCountFor(street: Street): number {
  switch (street) {
    case 'preflop':
      return 0;
    case 'flop':
      return 3;
    case 'turn':
      return 4;
    case 'river':
      return 5;
  }
}

export function validateDecisionSpot(spot: DecisionSpot): DecisionSpotValidationIssue[] {
  const issues: DecisionSpotValidationIssue[] = [];

  if (spot.heroCards.length !== 2) {
    issues.push({
      id: 'hero-count',
      message: 'Hero hole cards must contain exactly two cards.',
    });
  }

  const expected = boardCardCountFor(spot.street);
  if (spot.communityCards.length !== expected) {
    issues.push({
      id: 'board-count',
      message: `${spot.street} spots must contain exactly ${expected} community cards.`,
    });
  }

  const all = [...spot.heroCards, ...spot.communityCards];
  const seen = new Set<string>();
  for (const c of all) {
    const key = cardId(c);
    if (seen.has(key)) {
      issues.push({
        id: 'duplicate-cards',
        message: 'Duplicate cards are not allowed.',
      });
      break;
    }
    seen.add(key);
  }

  if (spot.potSize <= 0) {
    issues.push({ id: 'pot-size', message: 'Pot size must be greater than zero.' });
  }
  if (spot.effectiveStack <= 0) {
    issues.push({
      id: 'effective-stack',
      message: 'Effective stack must be greater than zero.',
    });
  }
  if (spot.amountToCall < 0) {
    issues.push({
      id: 'amount-to-call-negative',
      message: 'Amount to call cannot be negative.',
    });
  } else if (spot.amountToCall > spot.effectiveStack) {
    issues.push({
      id: 'amount-to-call-stack',
      message: 'Amount to call cannot exceed the effective stack.',
    });
  }

  if (spot.minimumRaiseTotal != null) {
    if (spot.minimumRaiseTotal <= 0) {
      issues.push({
        id: 'minimum-raise-positive',
        message: 'Minimum raise total must be greater than zero when present.',
      });
    }
    if (spot.minimumRaiseTotal <= spot.amountToCall) {
      issues.push({
        id: 'minimum-raise-call-relationship',
        message: 'Minimum raise total must be greater than the amount to call.',
      });
    }
    if (spot.minimumRaiseTotal > spot.effectiveStack) {
      issues.push({
        id: 'minimum-raise-stack',
        message: 'Minimum raise total cannot exceed the effective stack.',
      });
    }
    if (spot.amountToCall >= spot.effectiveStack) {
      issues.push({
        id: 'minimum-raise-no-chips-behind',
        message: 'Minimum raise total must be empty when there are no chips left to raise.',
      });
    }
  }

  if (spot.scenarioType === 'preflopFacingRaise' && spot.street !== 'preflop') {
    issues.push({
      id: 'scenario-preflop-street',
      message: 'Preflop Facing Raise spots must use the preflop street.',
    });
  }
  if (spot.street === 'preflop' && spot.scenarioType !== 'preflopFacingRaise') {
    issues.push({
      id: 'street-preflop-scenario',
      message: 'Preflop spots must use the Preflop Facing Raise scenario.',
    });
  }

  return issues;
}

export interface CustomSpotRecord {
  id: string;
  spot: DecisionSpot;
  createdAt: string;
}

export function parseCardList(input: string): Card[] {
  const out: Card[] = [];
  for (const tok of input.split(/[\s,]+/).filter(Boolean)) {
    const c = parseCardToken(tok);
    if (c) out.push(c);
  }
  return out;
}

function parseCardToken(tok: string): Card | null {
  if (tok.length < 2) return null;
  const suitRaw = tok.slice(-1).toLowerCase();
  const rankRaw = tok.slice(0, tok.length - 1).toUpperCase();
  const suits = ['c', 'd', 'h', 's'] as const;
  if (!(suits as readonly string[]).includes(suitRaw)) return null;
  let rank: number;
  switch (rankRaw) {
    case 'A':
      rank = 14;
      break;
    case 'K':
      rank = 13;
      break;
    case 'Q':
      rank = 12;
      break;
    case 'J':
      rank = 11;
      break;
    case 'T':
      rank = 10;
      break;
    default: {
      const n = Number.parseInt(rankRaw, 10);
      if (!Number.isFinite(n) || n < 2 || n > 9) return null;
      rank = n;
    }
  }
  return { rank: rank as Card['rank'], suit: suitRaw as Card['suit'] };
}
