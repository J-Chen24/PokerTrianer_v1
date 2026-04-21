export function potOddsToCall(amountToCall: number, potSize: number): number {
  if (amountToCall <= 0) return 0;
  const totalPotAfterCall = potSize + amountToCall;
  if (totalPotAfterCall <= 0) return 0;
  return amountToCall / totalPotAfterCall;
}

/**
 * Computes the set of side pots given each player's total contribution to the
 * pot and who is still eligible. Eligible means hasn't folded.
 */
export interface PotContribution {
  seat: number;
  contribution: number;
  folded: boolean;
}

export interface SidePot {
  amount: number;
  eligibleSeats: number[];
}

export function computeSidePots(contributions: PotContribution[]): SidePot[] {
  const sorted = [...contributions]
    .filter((c) => c.contribution > 0)
    .sort((a, b) => a.contribution - b.contribution);

  const pots: SidePot[] = [];
  let previous = 0;

  while (sorted.length > 0) {
    const first = sorted[0];
    if (!first) break;
    const level = first.contribution;
    const layer = level - previous;
    if (layer > 0) {
      const participants = sorted.length;
      const amount = layer * participants;
      const eligibleSeats = sorted.filter((c) => !c.folded).map((c) => c.seat);
      pots.push({ amount, eligibleSeats });
    }
    previous = level;
    // drop all whose contribution == level
    for (let i = sorted.length - 1; i >= 0; i -= 1) {
      const entry = sorted[i];
      if (!entry) continue;
      if (entry.contribution <= level) sorted.splice(i, 1);
    }
  }

  return pots;
}
