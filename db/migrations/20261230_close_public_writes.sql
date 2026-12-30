-- Close public writes on the website database.
--
-- Before: anyone holding the anon key could insert, update and delete site
-- content and files in the "images" bucket (policies with `true` for role public).
-- After: anon and authenticated can only read. /admin writes with the service
-- role key, which bypasses RLS.
--
-- Run only once the deployed site has a working SUPABASE_SERVICE_ROLE_KEY.
-- Safe to run more than once.

begin;

drop policy if exists "slider_insert" on public.slider;
drop policy if exists "slider_update" on public.slider;
drop policy if exists "slider_delete" on public.slider;
drop policy if exists "residences_insert" on public.residences;
drop policy if exists "residences_update" on public.residences;
drop policy if exists "residences_delete" on public.residences;
drop policy if exists "services_insert" on public.services;
drop policy if exists "services_update" on public.services;
drop policy if exists "services_delete" on public.services;
drop policy if exists "activities_insert" on public.activities;
drop policy if exists "activities_update" on public.activities;
drop policy if exists "activities_delete" on public.activities;
drop policy if exists "gallery_insert" on public.gallery;
drop policy if exists "gallery_update" on public.gallery;
drop policy if exists "gallery_delete" on public.gallery;
drop policy if exists "team_insert" on public.team;
drop policy if exists "team_update" on public.team;
drop policy if exists "team_delete" on public.team;
drop policy if exists "objectives_insert" on public.objectives;
drop policy if exists "objectives_update" on public.objectives;
drop policy if exists "objectives_delete" on public.objectives;
drop policy if exists "contact_insert" on public.contact;
drop policy if exists "contact_update" on public.contact;
drop policy if exists "contact_delete" on public.contact;
drop policy if exists "faqs_insert" on public.faqs;
drop policy if exists "faqs_update" on public.faqs;
drop policy if exists "faqs_delete" on public.faqs;
drop policy if exists "gc_insert" on public.gallery_subcategories;
drop policy if exists "gc_delete" on public.gallery_subcategories;

-- Storage: public image URLs keep working because the bucket is public.
drop policy if exists "images_insert" on storage.objects;
drop policy if exists "images_update" on storage.objects;
drop policy if exists "images_delete" on storage.objects;

-- Second barrier: without the table privilege, a write fails with an error even
-- if a permissive policy is added back by mistake.
revoke insert, update, delete, truncate on
  public.slider, public.residences, public.services, public.activities,
  public.gallery, public.gallery_subcategories, public.team,
  public.objectives, public.contact, public.faqs
from anon, authenticated;

-- Abort everything if any write policy is left under another name.
do $$
declare
  leftover text;
begin
  select string_agg(format('%I.%I: %I', schemaname, tablename, policyname), ', ')
    into leftover
    from pg_policies
   where cmd <> 'SELECT'
     and (schemaname = 'public' or (schemaname = 'storage' and tablename = 'objects'));

  if leftover is not null then
    raise exception 'Write policies still present: %', leftover;
  end if;
end $$;

commit;
