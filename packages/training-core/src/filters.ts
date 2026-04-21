import type {
  DecisionSpot,
  SpotDifficulty,
  SpotSourceFilter,
  Street,
} from '@pokertrainer/shared';
import { filterMatches } from '@pokertrainer/shared';

export const STREET_FILTERS = ['all', 'preflop', 'flop', 'turn', 'river'] as const;
export type StreetFilter = (typeof STREET_FILTERS)[number];

export const DIFFICULTY_FILTERS = ['all', 'easy', 'medium', 'hard'] as const;
export type DifficultyFilter = (typeof DIFFICULTY_FILTERS)[number];

export interface TrainingFilterState {
  source: SpotSourceFilter;
  street: StreetFilter;
  difficulty: DifficultyFilter;
}

export const DEFAULT_FILTER_STATE: TrainingFilterState = {
  source: 'all',
  street: 'all',
  difficulty: 'all',
};

export function streetFilterMatches(f: StreetFilter, street: Street): boolean {
  return f === 'all' || f === street;
}

export function difficultyFilterMatches(
  f: DifficultyFilter,
  difficulty: SpotDifficulty,
): boolean {
  return f === 'all' || f === difficulty;
}

export function applyFilters(
  spots: DecisionSpot[],
  filter: TrainingFilterState,
): DecisionSpot[] {
  return spots.filter(
    (spot) =>
      filterMatches(filter.source, spot.source) &&
      streetFilterMatches(filter.street, spot.street) &&
      difficultyFilterMatches(filter.difficulty, spot.difficulty),
  );
}
