import { ComingSoon } from '@/components/layout/ComingSoon';

export default function LeaderboardsPage() {
  return (
    <ComingSoon
      title="Leaderboards"
      subtitle="Top-rated players per queue, with weekly rank decay."
      notes={[
        'Honest rating uncertainty: Calibrating players are hidden.',
        'Reset or decay at the end of each competitive week.',
      ]}
    />
  );
}
