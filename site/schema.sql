-- Beat store schema (Supabase / Postgres). Working name: 100K
create table public.beats (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  slug text unique not null,
  bpm int, musical_key text, genre text, tags text[] default '{}',
  cover_url text, preview_url text,          -- public bucket "previews"
  master_path text,                          -- private bucket "masters" (WAV, stems)
  published boolean default false,
  created_at timestamptz default now()
);
create table public.licenses (
  id serial primary key,
  name text not null,            -- MP3, WAV, Trackout, Exclusive
  files text not null, description text,
  default_price_cents int not null
);
create table public.beat_prices (
  beat_id uuid references public.beats on delete cascade,
  license_id int references public.licenses,
  price_cents int not null,
  primary key (beat_id, license_id)
);
create table public.orders (
  id uuid primary key default gen_random_uuid(),
  buyer_email text not null, beat_id uuid references public.beats,
  license_id int references public.licenses,
  amount_cents int not null, status text default 'pending', -- pending/paid
  payment_ref text, created_at timestamptz default now()
);
alter table public.beats enable row level security;
alter table public.licenses enable row level security;
alter table public.beat_prices enable row level security;
alter table public.orders enable row level security;
create policy "public read beats" on public.beats for select using (published);
create policy "public read licenses" on public.licenses for select using (true);
create policy "public read prices" on public.beat_prices for select using (true);
-- orders: no public policy; only server/admin (service role) reads/writes.
insert into public.licenses (name, files, default_price_cents) values
 ('MP3','MP3 tagué, usage non exclusif',1999),
 ('WAV','MP3 + WAV, usage non exclusif',3999),
 ('Trackout','WAV + pistes séparées',7999),
 ('Exclusive','Tous fichiers, droits exclusifs',24999);

-- Storage + droits admin (à lancer après avoir créé ton utilisateur admin dans Authentication > Users)
insert into storage.buckets (id,name,public) values ('previews','previews',true) on conflict do nothing;
insert into storage.buckets (id,name,public) values ('masters','masters',false) on conflict do nothing;
create policy "public read previews" on storage.objects for select using (bucket_id='previews');
create policy "admin upload previews" on storage.objects for insert to authenticated with check (bucket_id in ('previews','masters'));
create policy "admin manage beats" on public.beats for all to authenticated using (true) with check (true);
-- IMPORTANT: désactive les inscriptions publiques (Authentication > Providers > Email > "Allow new users to sign up" = off)
-- sinon n'importe qui pourrait se créer un compte et publier.
