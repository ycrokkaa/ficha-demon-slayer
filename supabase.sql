-- Ficha Caçadores & Demônios: tabela de fichas por conta.
-- Rode tudo isto no Supabase: SQL Editor > New query > Run.

create table if not exists public.fichas (
  user_id   uuid    not null default auth.uid() references auth.users(id) on delete cascade,
  id        text    not null,
  nome      text    not null default '',
  dados     jsonb   not null,
  updated   bigint  not null,              -- horário da última edição, em milissegundos
  apagada   boolean not null default false, -- marca de exclusão, para sincronizar entre aparelhos
  criada_em timestamptz not null default now(),
  primary key (user_id, id)
);

-- Cada pessoa só enxerga e altera as próprias fichas.
alter table public.fichas enable row level security;

drop policy if exists "ler as próprias fichas" on public.fichas;
drop policy if exists "criar as próprias fichas" on public.fichas;
drop policy if exists "editar as próprias fichas" on public.fichas;
drop policy if exists "apagar as próprias fichas" on public.fichas;

create policy "ler as próprias fichas" on public.fichas
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "criar as próprias fichas" on public.fichas
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "editar as próprias fichas" on public.fichas
  for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "apagar as próprias fichas" on public.fichas
  for delete to authenticated using ((select auth.uid()) = user_id);

-- Visitantes sem login não têm acesso nenhum.
revoke all on public.fichas from anon;
grant select, insert, update, delete on public.fichas to authenticated;
