import type { DecisionSpot, PlayerAction, TrainingFeedback } from '@pokertrainer/shared';

export interface ReviewEntry {
  id: string;
  spotId: string;
  spot: DecisionSpot;
  action: PlayerAction;
  feedback: TrainingFeedback;
  source: 'training' | 'ranked';
  handId: string | null;
  tags: string[];
  note: string | null;
  createdAt: string;
}

export interface ReviewStore {
  list(limit?: number): Promise<ReviewEntry[]>;
  get(id: string): Promise<ReviewEntry | null>;
  append(entry: ReviewEntry): Promise<void>;
  remove(id: string): Promise<void>;
  clear(): Promise<void>;
  update(id: string, patch: Partial<Pick<ReviewEntry, 'tags' | 'note'>>): Promise<void>;
}
