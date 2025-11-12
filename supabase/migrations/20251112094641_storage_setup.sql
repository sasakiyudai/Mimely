-- ============================================================
-- Supabase Storage Setup
-- Create buckets and policies for media storage
-- ============================================================

-- Create storage buckets
INSERT INTO storage.buckets (id, name, public)
VALUES
  ('media-assets', 'media-assets', false),
  ('generated-media', 'generated-media', true),
  ('thumbnails', 'thumbnails', true)
ON CONFLICT (id) DO NOTHING;

-- ============================================================
-- Storage Policies for media-assets bucket
-- ============================================================

-- Users can upload their own files
CREATE POLICY "Users can upload own media assets"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'media-assets' AND
  auth.uid()::text = (storage.foldername(name))[1]
);

-- Users can view their own files
CREATE POLICY "Users can view own media assets"
ON storage.objects FOR SELECT
TO authenticated
USING (
  bucket_id = 'media-assets' AND
  auth.uid()::text = (storage.foldername(name))[1]
);

-- Users can delete their own files
CREATE POLICY "Users can delete own media assets"
ON storage.objects FOR DELETE
TO authenticated
USING (
  bucket_id = 'media-assets' AND
  auth.uid()::text = (storage.foldername(name))[1]
);

-- ============================================================
-- Storage Policies for generated-media bucket
-- ============================================================

-- Users can upload their own generated media
CREATE POLICY "Users can upload own generated media"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'generated-media' AND
  auth.uid()::text = (storage.foldername(name))[1]
);

-- Anyone can view generated media (public bucket)
CREATE POLICY "Anyone can view generated media"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'generated-media');

-- Users can delete their own generated media
CREATE POLICY "Users can delete own generated media"
ON storage.objects FOR DELETE
TO authenticated
USING (
  bucket_id = 'generated-media' AND
  auth.uid()::text = (storage.foldername(name))[1]
);

-- ============================================================
-- Storage Policies for thumbnails bucket
-- ============================================================

-- Users can upload their own thumbnails
CREATE POLICY "Users can upload own thumbnails"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'thumbnails' AND
  auth.uid()::text = (storage.foldername(name))[1]
);

-- Anyone can view thumbnails (public bucket)
CREATE POLICY "Anyone can view thumbnails"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'thumbnails');

-- Users can delete their own thumbnails
CREATE POLICY "Users can delete own thumbnails"
ON storage.objects FOR DELETE
TO authenticated
USING (
  bucket_id = 'thumbnails' AND
  auth.uid()::text = (storage.foldername(name))[1]
);
