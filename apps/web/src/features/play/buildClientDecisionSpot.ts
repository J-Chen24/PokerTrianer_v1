'use client';

import type {
  Card,
  DecisionSpot,
  Position,
  PublicHandState,
  SpotScenarioType,
} from '@pokertrainer/shared';

/**
 * Client mirror of the server's buildDecisionSpotForSeat. Used for recording
 * ranked hero decisions into Review as drillable training spots.
 */
export function buildClientDecisionSpot(args: {
  spotId: string;
  hand: PublicHandState;
  heroSeat: number;
  heroCards: [Card, Card];
}): DecisionSpot | null {
  const { spotId, hand, heroSeat, heroCards } = args;
  const seat = hand.seats.find((s) => s.seat === heroSeat);
  if (!seat) return null;
  return {
    id: spotId,
    heroCards,
    communityCards: [...hand.board],
    potSize: hand.pot,
    effectiveStack: seat.stack,
    heroPosition: inferPosition(hand, heroSeat),
    street: hand.street,
    scenarioType: inferScenario(hand),
    difficulty: 'medium',
    source: 'gameMode',
    amountToCall: hand.amountToCall,
    minimumRaiseTotal: hand.minimumRaiseTotal,
  };
}

function inferPosition(hand: PublicHandState, heroSeat: number): Position {
  const seatIds = hand.seats.map((s) => s.seat).sort((a, b) => a - b);
  const buttonIdx = seatIds.indexOf(hand.buttonSeat);
  const heroIdx = seatIds.indexOf(heroSeat);
  if (buttonIdx === -1 || heroIdx === -1) return 'BTN';
  const n = seatIds.length;
  const offset = (heroIdx - buttonIdx + n) % n;
  if (n === 2) return offset === 0 ? 'BTN' : 'BB';
  const layout: Position[] = ['BTN', 'SB', 'BB', 'UTG', 'HJ', 'CO'];
  return layout[offset] ?? 'BTN';
}

function inferScenario(hand: PublicHandState): SpotScenarioType {
  if (hand.street === 'preflop') return 'preflopFacingRaise';
  if (hand.amountToCall > 0) return 'facingBet';
  return 'cBetDecision';
}
