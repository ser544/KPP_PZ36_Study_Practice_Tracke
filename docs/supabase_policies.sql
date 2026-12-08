-- Виконайте цей скрипт у Supabase: SQL Editor → New query → Run.
--
-- 1. Створює публічний bucket "avatars" (файли до 5 МБ, лише JPG/PNG/WebP).
-- 2. Дозволяє застосунку читати, додавати, замінювати й видаляти файли
--    саме цього bucket. Користувачі входять через Firebase, а не через
--    Supabase Auth, тому застосунок звертається до Supabase з роллю anon.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'avatars',
  'avatars',
  true,
  5242880,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
set public = true,
    file_size_limit = 5242880,
    allowed_mime_types = array['image/jpeg', 'image/png', 'image/webp'];

create policy "avatars: read"
  on storage.objects for select
  to anon, authenticated
  using (bucket_id = 'avatars');

create policy "avatars: insert"
  on storage.objects for insert
  to anon, authenticated
  with check (bucket_id = 'avatars');

create policy "avatars: update"
  on storage.objects for update
  to anon, authenticated
  using (bucket_id = 'avatars')
  with check (bucket_id = 'avatars');

create policy "avatars: delete"
  on storage.objects for delete
  to anon, authenticated
  using (bucket_id = 'avatars');
