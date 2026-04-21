import { ComingSoon } from '@/components/layout/ComingSoon';

export default function StrategyProfilesPage() {
  return (
    <ComingSoon
      title="Strategy profile editor"
      subtitle="User-configurable rule-based strategy profiles. Phase 11 surface."
      notes={[
        'Parameter sets: continuing width, raise thresholds, sizing style.',
        'Saved profiles can be used as agents in Simulation.',
      ]}
    />
  );
}
