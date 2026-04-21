import { TrainingScreen } from '@/features/training/TrainingScreen';

import { BUILT_IN_SPOTS } from '@pokertrainer/training-core';

export default function TrainPage() {
  return <TrainingScreen builtInSpots={BUILT_IN_SPOTS} />;
}
