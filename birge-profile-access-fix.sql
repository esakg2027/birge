-- BIRGE: allow users to upload only their own avatar before 18+ verification.
-- Profile gallery uploads remain restricted by birge_profile_media_storage_insert.
drop policy if exists "birge_avatar_upload_own" on storage.objects;
create policy "birge_avatar_upload_own"
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'birge-private'
  and (storage.foldername(name))[1] = (select auth.uid())::text
  and (storage.foldername(name))[2] = 'avatar'
);

-- The browser recorder may produce WebM video. Keep the bucket private and
-- permit only the formats handled by the BIRGE upload UI.
update storage.buckets
set allowed_mime_types = array[
  'image/jpeg','image/png','image/webp','image/heic',
  'video/mp4','video/quicktime','video/webm',
  'audio/mpeg','audio/mp4','audio/webm',
  'application/pdf','application/msword',
  'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
]
where id = 'birge-private';
