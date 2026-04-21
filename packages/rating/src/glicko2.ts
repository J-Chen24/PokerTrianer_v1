/**
 * Glicko-2 implementation (single-period update) tailored for a multi-player
 * Sit-and-Go. Each player is rated against every other seated player in the
 * match using pairwise expected score vs actual placement-score.
 *
 * References: Glickman (2013). Glickman's system parameters at default:
 *   tau (volatility change) = 0.5
 *   Glicko-2 scale: r' = (r - 1500) / 173.7178, RD' = RD / 173.7178
 *
 * Multi-player adaptation: a player's "score" against each opponent is
 * 1 if they placed better, 0.5 if tied placement, 0 if placed worse.
 */

export interface GlickoRating {
  mmr: number; // visible rating (Glicko-1 scale, center 1500)
  rd: number; // rating deviation (Glicko-1 scale)
  volatility: number;
}

export const DEFAULT_RATING: GlickoRating = {
  mmr: 1500,
  rd: 350,
  volatility: 0.06,
};

const TAU = 0.5;
const EPS = 1e-6;
const SCALE = 173.7178;

export interface OpponentResult {
  opponent: GlickoRating;
  /** 1 = beat opponent (better placement), 0.5 = tie, 0 = lost. */
  score: number;
}

/**
 * Compute the post-match Glicko-2 rating given all pairwise results.
 */
export function updateGlicko(rating: GlickoRating, opponents: OpponentResult[]): GlickoRating {
  if (opponents.length === 0) {
    // No games: RD -> sqrt(RD^2 + volatility^2) (small inflation)
    const phi = rating.rd / SCALE;
    const sigma = rating.volatility;
    const newPhi = Math.sqrt(phi * phi + sigma * sigma);
    return { mmr: rating.mmr, rd: newPhi * SCALE, volatility: sigma };
  }

  const mu = (rating.mmr - 1500) / SCALE;
  const phi = rating.rd / SCALE;
  const sigma = rating.volatility;

  let vInv = 0;
  let delta = 0;
  for (const op of opponents) {
    const muJ = (op.opponent.mmr - 1500) / SCALE;
    const phiJ = op.opponent.rd / SCALE;
    const g = gFun(phiJ);
    const e = eFun(mu, muJ, phiJ);
    vInv += g * g * e * (1 - e);
    delta += g * (op.score - e);
  }
  const v = 1 / vInv;
  const deltaScaled = v * delta;

  // Volatility update via iterative algorithm (Algorithm 1 / Glickman 2013)
  const a = Math.log(sigma * sigma);
  const f = (x: number): number => {
    const ex = Math.exp(x);
    const num = ex * (deltaScaled * deltaScaled - phi * phi - v - ex);
    const den = 2 * (phi * phi + v + ex) * (phi * phi + v + ex);
    return num / den - (x - a) / (TAU * TAU);
  };

  let A = a;
  let B: number;
  if (deltaScaled * deltaScaled > phi * phi + v) {
    B = Math.log(deltaScaled * deltaScaled - phi * phi - v);
  } else {
    let k = 1;
    while (f(a - k * TAU) < 0) k += 1;
    B = a - k * TAU;
  }
  let fA = f(A);
  let fB = f(B);
  while (Math.abs(B - A) > EPS) {
    const C = A + ((A - B) * fA) / (fB - fA);
    const fC = f(C);
    if (fC * fB <= 0) {
      A = B;
      fA = fB;
    } else {
      fA = fA / 2;
    }
    B = C;
    fB = fC;
  }
  const newSigma = Math.exp(A / 2);

  const phiStar = Math.sqrt(phi * phi + newSigma * newSigma);
  const newPhi = 1 / Math.sqrt(1 / (phiStar * phiStar) + vInv);
  const newMu = mu + newPhi * newPhi * delta;
  return {
    mmr: newMu * SCALE + 1500,
    rd: newPhi * SCALE,
    volatility: newSigma,
  };
}

/**
 * Multi-player update for an SNG. Each player's post-match rating is computed
 * against the other N-1 players using placement-based pairwise scores.
 */
export function updateMultiplayer(
  players: Array<{ rating: GlickoRating; placement: number }>,
): GlickoRating[] {
  const results: GlickoRating[] = [];
  for (let i = 0; i < players.length; i += 1) {
    const self = players[i]!;
    const opps: OpponentResult[] = [];
    for (let j = 0; j < players.length; j += 1) {
      if (i === j) continue;
      const opp = players[j]!;
      let score: number;
      if (self.placement < opp.placement) score = 1;
      else if (self.placement > opp.placement) score = 0;
      else score = 0.5;
      opps.push({ opponent: opp.rating, score });
    }
    results.push(updateGlicko(self.rating, opps));
  }
  return results;
}

function gFun(phi: number): number {
  return 1 / Math.sqrt(1 + (3 * phi * phi) / (Math.PI * Math.PI));
}

function eFun(mu: number, muJ: number, phiJ: number): number {
  return 1 / (1 + Math.exp(-gFun(phiJ) * (mu - muJ)));
}
