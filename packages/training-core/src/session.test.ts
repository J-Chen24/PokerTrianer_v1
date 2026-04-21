import { describe, expect, it } from 'vitest';

import { BUILT_IN_SPOTS } from './builtInSpots';
import { applyFilters, DEFAULT_FILTER_STATE } from './filters';
import {
  advance,
  currentSpot,
  recordDecision,
  startSession,
} from './session';
import { summarize } from './summary';

describe('training session', () => {
  it('applyFilters returns all built-in spots when filter is all/all/all', () => {
    const filtered = applyFilters(BUILT_IN_SPOTS, DEFAULT_FILTER_STATE);
    expect(filtered.length).toBe(BUILT_IN_SPOTS.length);
  });

  it('filters by street', () => {
    const filtered = applyFilters(BUILT_IN_SPOTS, {
      ...DEFAULT_FILTER_STATE,
      street: 'flop',
    });
    expect(filtered.length).toBeGreaterThan(0);
    expect(filtered.every((s) => s.street === 'flop')).toBe(true);
  });

  it('startSession and recordDecision generate feedback', () => {
    const session = startSession(BUILT_IN_SPOTS);
    const spot = currentSpot(session);
    expect(spot).not.toBeNull();
    const result = recordDecision(session, { type: 'call', amount: 9 });
    expect(result).not.toBeNull();
    expect(result?.record.feedback.recommendedAction).toBeTruthy();
  });

  it('advance moves to next spot and marks complete at end', () => {
    let session = startSession(BUILT_IN_SPOTS.slice(0, 2));
    expect(session.complete).toBe(false);
    session = advance(session);
    session = advance(session);
    expect(session.complete).toBe(true);
  });

  it('summarize aggregates reasonable count and hand strength tiers', () => {
    let session = startSession(BUILT_IN_SPOTS.slice(0, 3));
    for (let i = 0; i < 3; i += 1) {
      const spot = currentSpot(session);
      if (!spot) break;
      const res = recordDecision(session, { type: 'fold', amount: 0 });
      if (res) session = advance(res.state);
    }
    const summary = summarize(session.decisions);
    expect(summary.totalDecisions).toBe(3);
    expect(
      summary.premiumCount + summary.strongCount + summary.mediumCount + summary.weakCount,
    ).toBe(3);
  });
});
