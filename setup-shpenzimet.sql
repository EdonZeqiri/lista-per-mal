-- Tabela për tab-in "Shpenzimet". Ngjite krejt këtë në Supabase > SQL Editor dhe shtyp Run.
-- Listën ekzistuese nuk e prek.
create table if not exists public.lista_expenses (
  id text primary key check (length(id) <= 40),
  who text not null check (length(who) between 1 and 40),
  amount integer not null check (amount between 0 and 10000000), -- në centë
  note text not null default '' check (length(note) <= 60),
  at bigint not null
);
alter table public.lista_expenses enable row level security;
grant select, insert, update, delete on public.lista_expenses to anon;
create policy lista_expenses_anon on public.lista_expenses for all to anon using (true) with check (true);
