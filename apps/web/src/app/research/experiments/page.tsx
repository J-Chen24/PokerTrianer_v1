import { ComingSoon } from '@/components/layout/ComingSoon';

export default function ExperimentsPage() {
  return (
    <ComingSoon
      title="Experiment presets"
      subtitle="Saved simulation configurations for reruns. Phase 10 surface."
      notes={[
        'Pair a strategy profile with a spot pack.',
        'Rerun with one click and diff against prior results.',
      ]}
    />
  );
}
