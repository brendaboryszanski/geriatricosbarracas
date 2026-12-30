-- ==============================================
-- Geriátricos Barracas — Schema completo
-- Refleja el estado real de la base en Supabase
-- Última actualización: 2026-12-30 (con db/migrations aplicadas)
-- ==============================================

-- Slider (hero carousel)
create table slider (
  id bigint primary key generated always as identity,
  image_url text not null,
  caption text not null default '',
  "order" int not null default 0
);

-- Residencias
create table residences (
  id bigint primary key generated always as identity,
  name text not null,
  address text not null default '',
  phone text not null default '',
  description text not null default '',
  amenities jsonb not null default '[]'
);

-- Servicios
create table services (
  id bigint primary key generated always as identity,
  title text not null,
  description text not null default '',
  "order" int not null default 0,
  icon text
);

-- Actividades
create table activities (
  id bigint primary key generated always as identity,
  title text not null,
  description text not null default '',
  image_url text not null default '',
  "order" int not null default 0
);

-- Galería de fotos
create table gallery (
  id bigint primary key generated always as identity,
  title text not null default '',
  image_url text not null,
  category text not null check (category in ('Momentos', 'Lesa', 'Rincon')),
  residence text not null default 'Ambas',
  subcategory text not null default 'Otros'
);

-- Subcategorías de galería (lookup table)
create table gallery_subcategories (
  id bigint primary key generated always as identity,
  name text not null unique
);

-- Equipo
create table team (
  id bigint primary key generated always as identity,
  name text not null,
  role text not null default '',
  photo_url text not null default '',
  bio text not null default '',
  is_owner boolean not null default false,
  "order" int not null default 0
);

-- Objetivos
create table objectives (
  id bigint primary key generated always as identity,
  target text not null check (target in ('residentes', 'familiares')),
  title text not null,
  description text not null default ''
);

-- Contacto (key-value)
create table contact (
  id bigint primary key generated always as identity,
  key text not null unique,
  value text not null default ''
);

-- FAQs
create table faqs (
  id bigint primary key generated always as identity,
  question text not null,
  answer text not null,
  "order" int not null default 99,
  created_at timestamptz default now()
);

-- ==============================================
-- RLS + Políticas
-- ==============================================

alter table slider enable row level security;
alter table residences enable row level security;
alter table services enable row level security;
alter table activities enable row level security;
alter table gallery enable row level security;
alter table gallery_subcategories enable row level security;
alter table team enable row level security;
alter table objectives enable row level security;
alter table contact enable row level security;
alter table faqs enable row level security;

-- Lectura pública
create policy "slider_select" on slider for select using (true);
create policy "residences_select" on residences for select using (true);
create policy "services_select" on services for select using (true);
create policy "activities_select" on activities for select using (true);
create policy "gallery_select" on gallery for select using (true);
create policy "team_select" on team for select using (true);
create policy "objectives_select" on objectives for select using (true);
create policy "contact_select" on contact for select using (true);
create policy "faqs_select" on faqs for select using (true);

create policy "gc_select" on gallery_subcategories for select using (true);

-- Escritura: ninguna política para anon ni authenticated.
-- El admin escribe desde el servidor con la service role key, que saltea RLS.
revoke insert, update, delete, truncate on
  slider, residences, services, activities, gallery,
  gallery_subcategories, team, objectives, contact, faqs
from anon, authenticated;

-- ==============================================
-- Storage: crear bucket "images" con acceso público
-- (hacer desde el dashboard de Supabase)
-- Sin políticas de escritura en storage.objects: las subidas usan service role.
-- ==============================================

create policy "images_select" on storage.objects for select using (bucket_id = 'images');
