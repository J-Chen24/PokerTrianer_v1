import type { DecisionSpot, Position, SpotScenarioType } from '@pokertrainer/shared';

import type { HandState } from './handState';

/**
 * Builds a DecisionSpot for a given seat based on the current hand state.
 * This is the input shape the heuristic engine + DQS scorer expect.
 */
export function buildDecisionSpotForSeat(
  hand: HandState,
  seatId: number,
  spotId: string,
): DecisionSpot | null {
  const hs = hand.seats.find((s) => s.seat === seatId);
  if (!hs || !hs.holeCards) return null;
  const toCall = hand.amountToCallFor(seatId);
  const minRaise = hand.minimumRaiseTotalFor(seatId);
  const pot = hand.seats.reduce((acc, s) => acc + s.committedTotal, 0);

  return {
    id: spotId,
    heroCards: hs.holeCards,
    communityCards: hand.board.slice(),
    potSize: pot,
    effectiveStack: hs.stack,
    heroPosition: inferPosition(hand, seatId),
    street: hand.street,
    scenarioType: inferScenario(hand, toCall),
    difficulty: 'medium',
    source: 'gameMode',
    amountToCall: toCall,
    minimumRaiseTotal: minRaise,
  };
}

function inferPosition(hand: HandState, seatId: number): Position {
  // Rough heuristic. With 2-seat HU, button = BTN, non-button = BB. For 6-max
  // we walk seat offsets from button: 0=BTN, 1=SB, 2=BB, 3=UTG, 4=HJ, 5=CO.
  const seats = hand.seats.map((s) => s.seat).sort((a, b) => a - b);
  const buttonIdx = seats.indexOf(hand.config.buttonSeat);
  const n = seats.length;
  if (buttonIdx === -1) return 'BTN';
  const targetIdx = seats.indexOf(seatId);
  if (targetIdx === -1) return 'BTN';
  const offset = (targetIdx - buttonIdx + n) % n;
  if (n === 2) return offset === 0 ? 'BTN' : 'BB';
  const layout: Position[] = ['BTN', 'SB', 'BB', 'UTG', 'HJ', 'CO'];
  return layout[offset] ?? 'BTN';
}

function inferScenario(hand: HandState, toCall: number): SpotScenarioType {
  if (hand.street === 'preflop') return 'preflopFacingRaise';
  if (toCall > 0) return 'facingBet';
  return 'cBetDecision';
}
