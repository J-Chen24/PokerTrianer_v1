import { SpotEditorScreen } from '@/features/spots/SpotEditorScreen';

export default async function EditSpotPage({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const { id } = await params;
  return <SpotEditorScreen mode="edit" id={id} />;
}
