import { SimulationScreen } from '@/features/simulation/SimulationScreen';

import { BUILT_IN_SPOTS } from '@pokertrainer/training-core';

export default function SimulatePage() {
  return <SimulationScreen spots={BUILT_IN_SPOTS} />;
}
