import { ComingSoon } from '@/components/layout/ComingSoon';

export default function BenchmarksPage() {
  return (
    <ComingSoon
      title="Benchmark history"
      subtitle="Persisted simulation results. Phase 10 surface."
      notes={[
        'Store summary snapshots per run (no raw per-trial logs).',
        'Compare two runs head-to-head with a breakdown table.',
        'Interpretation layer explains the rough differences.',
      ]}
    />
  );
}
