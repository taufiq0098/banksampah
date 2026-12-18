create table public.setoran_sampah (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid()
    references auth.users(id) on delete cascade,
  jenis_sampah text not null,
  berat_kg numeric(8,2) not null check (berat_kg > 0),
  catatan text,
  tanggal date not null default current_date,
  created_at timestamptz not null default now()
);

create index setoran_sampah_user_id_idx
  on public.setoran_sampah (user_id);

alter table public.setoran_sampah enable row level security;

revoke all on public.setoran_sampah from anon, authenticated;

grant select (id, user_id, jenis_sampah, berat_kg, catatan, tanggal, created_at)
  on public.setoran_sampah to authenticated;
grant insert (jenis_sampah, berat_kg, catatan, tanggal)
  on public.setoran_sampah to authenticated;
grant update (jenis_sampah, berat_kg, catatan, tanggal)
  on public.setoran_sampah to authenticated;
grant delete on public.setoran_sampah to authenticated;

create policy "setoran_select_own" on public.setoran_sampah
  for select to authenticated
  using ((select auth.uid()) = user_id);

create policy "setoran_insert_own" on public.setoran_sampah
  for insert to authenticated
  with check ((select auth.uid()) = user_id);

create policy "setoran_update_own" on public.setoran_sampah
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "setoran_delete_own" on public.setoran_sampah
  for delete to authenticated
  using ((select auth.uid()) = user_id);
