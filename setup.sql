-- Ngjite krejt këtë në Supabase > SQL Editor dhe shtyp Run.
create table if not exists public.lista_items (
  id text primary key check (length(id) <= 40),
  name text not null check (length(name) between 1 and 60),
  cat text not null check (length(cat) <= 60),
  "order" bigint not null
);
create table if not exists public.lista_claims (
  id text primary key check (length(id) <= 40),
  item text not null references public.lista_items(id) on delete cascade,
  who text not null check (length(who) between 1 and 40),
  qty text not null default '' check (length(qty) <= 30),
  got boolean not null default false,
  at bigint not null
);

-- Kushdo me link mund të lexojë, shtojë, ndryshojë dhe fshijë, por vetëm në këto dy tabela.
alter table public.lista_items enable row level security;
alter table public.lista_claims enable row level security;
grant usage on schema public to anon;
grant select, insert, update, delete on public.lista_items, public.lista_claims to anon;
drop policy if exists lista_items_anon on public.lista_items;
drop policy if exists lista_claims_anon on public.lista_claims;
create policy lista_items_anon on public.lista_items for all to anon using (true) with check (true);
create policy lista_claims_anon on public.lista_claims for all to anon using (true) with check (true);

insert into public.lista_items (id, name, cat, "order") values
  ('a01', 'Qebapa', 'Ushqimi', 1),
  ('a02', 'Qyfte', 'Ushqimi', 2),
  ('a03', 'Suxhuk', 'Ushqimi', 3),
  ('a04', 'Samuna', 'Ushqimi', 4),
  ('a05', 'Kastraveca', 'Ushqimi', 5),
  ('a06', 'Keçap', 'Ushqimi', 6),
  ('a07', 'Majonezë', 'Ushqimi', 7),
  ('a08', 'Djathë', 'Ushqimi', 8),
  ('a09', 'Kripë', 'Ushqimi', 9),
  ('a10', 'Vegetë', 'Ushqimi', 10),
  ('a11', 'Coca-Cola Zero', 'Pije', 11),
  ('a12', 'Fanta', 'Pije', 12),
  ('a13', 'Lëngje frutash', 'Pije', 13),
  ('a14', 'Ujë', 'Pije', 14),
  ('a15', 'Çipsa', 'Snacks', 15),
  ('a16', 'Smoki', 'Snacks', 16),
  ('a17', 'Çokollata', 'Snacks', 17),
  ('a18', 'Farëra', 'Snacks', 18),
  ('a19', 'Qumësht', 'Për fëmijët', 19),
  ('a20', 'Lëngje të vogla', 'Për fëmijët', 20),
  ('a21', 'Biskota', 'Për fëmijët', 21),
  ('a22', 'Jogurt', 'Për fëmijët', 22),
  ('a23', 'Banane', 'Për fëmijët', 23),
  ('a24', 'Kinder', 'Për fëmijët', 24),
  ('a25', 'Kafe', 'Kafe dhe çaj', 25),
  ('a26', 'Çaj', 'Kafe dhe çaj', 26),
  ('a27', 'Sheqer', 'Kafe dhe çaj', 27),
  ('a28', 'Qymyr', 'Të tjera', 28),
  ('a29', 'Ndezës për zjarr', 'Të tjera', 29),
  ('a30', 'Pjata', 'Të tjera', 30),
  ('a31', 'Gota', 'Të tjera', 31),
  ('a32', 'Pirunë', 'Të tjera', 32),
  ('a33', 'Palloma', 'Të tjera', 33),
  ('a34', 'Folie alumini', 'Të tjera', 34),
  ('a35', 'Qese të zeza', 'Të tjera', 35)
on conflict (id) do nothing;
