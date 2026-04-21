import { ReviewDetailScreen } from '@/features/review/ReviewDetailScreen';

export default async function ReviewDetailPage({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const { id } = await params;
  return <ReviewDetailScreen id={id} />;
}
