-- श्री स्वामी कृषी केंद्र: सुरक्षित वेबसाइट संपादन
create table if not exists public.site_settings (
  id integer primary key check (id = 1),
  hero_image_url text,
  tagline text,
  updated_at timestamptz not null default now()
);
insert into public.site_settings (id, hero_image_url, tagline)
values (1, null, 'आपलं दुकान, आपल्या शेतीच्या प्रगतीचं ठिकाण!')
on conflict (id) do nothing;

create table if not exists public.site_admins (
  user_id uuid primary key references auth.users(id) on delete cascade
);

alter table public.site_settings enable row level security;
alter table public.site_admins enable row level security;

drop policy if exists "Public can read site settings" on public.site_settings;
create policy "Public can read site settings"
on public.site_settings for select using (true);

drop policy if exists "Only approved admins can update settings" on public.site_settings;
create policy "Only approved admins can update settings"
on public.site_settings for update to authenticated
using (exists (select 1 from public.site_admins a where a.user_id = auth.uid()))
with check (exists (select 1 from public.site_admins a where a.user_id = auth.uid()));

drop policy if exists "Admins can read their admin record" on public.site_admins;
create policy "Admins can read their admin record"
on public.site_admins for select to authenticated
using (user_id = auth.uid());

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('site-images', 'site-images', true, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do nothing;

drop policy if exists "Public can view site images" on storage.objects;
create policy "Public can view site images"
on storage.objects for select using (bucket_id = 'site-images');

drop policy if exists "Approved admins can upload site images" on storage.objects;
create policy "Approved admins can upload site images"
on storage.objects for insert to authenticated
with check (bucket_id = 'site-images' and exists (select 1 from public.site_admins a where a.user_id = auth.uid()));

drop policy if exists "Approved admins can update site images" on storage.objects;
create policy "Approved admins can update site images"
on storage.objects for update to authenticated
using (bucket_id = 'site-images' and exists (select 1 from public.site_admins a where a.user_id = auth.uid()))
with check (bucket_id = 'site-images' and exists (select 1 from public.site_admins a where a.user_id = auth.uid()));

drop policy if exists "Approved admins can delete site images" on storage.objects;
create policy "Approved admins can delete site images"
on storage.objects for delete to authenticated
using (bucket_id = 'site-images' and exists (select 1 from public.site_admins a where a.user_id = auth.uid()));
