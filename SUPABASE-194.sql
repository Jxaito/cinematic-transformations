-- Cinematic Transformations 1.9.4
-- Ejecutar en Supabase SQL Editor del proyecto cbvyfydpcedjyxiiwrol.
create table if not exists public.cinematic_templates (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null check (char_length(name) between 1 and 60),
  category text not null default 'General' check (char_length(category) <= 40),
  template jsonb not null,
  is_public boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint cinematic_templates_payload_size check (pg_column_size(template) <= 100000)
);
create index if not exists cinematic_templates_public_created_idx
  on public.cinematic_templates (created_at desc) where is_public = true;
alter table public.cinematic_templates enable row level security;
drop policy if exists "Public templates are readable" on public.cinematic_templates;
create policy "Public templates are readable" on public.cinematic_templates
  for select using (is_public = true or owner_id = auth.uid());
drop policy if exists "Users publish their own templates" on public.cinematic_templates;
create policy "Users publish their own templates" on public.cinematic_templates
  for insert to authenticated with check (owner_id = auth.uid());
drop policy if exists "Owners update their templates" on public.cinematic_templates;
create policy "Owners update their templates" on public.cinematic_templates
  for update to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());
drop policy if exists "Owners delete their templates" on public.cinematic_templates;
create policy "Owners delete their templates" on public.cinematic_templates
  for delete to authenticated using (owner_id = auth.uid());
grant select, insert, update, delete on public.cinematic_templates to authenticated;
grant select on public.cinematic_templates to anon;
