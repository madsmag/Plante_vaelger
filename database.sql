-- Plante Vælger: database til Supabase.
-- Kør hele filen i Supabase under SQL Editor. Den kan køres igen uden at overskrive planter.

create table if not exists public.planter (
  id          uuid primary key default gen_random_uuid(),
  navn        text not null check (char_length(btrim(navn)) between 1 and 100),
  latin       text not null default '' check (char_length(latin) <= 120),
  type        text not null default 'andet'
              check (type in ('staude','enaarig','toaarig','loeg','urt','busk','slyng','trae','andet')),
  hoejde_min  integer check (hoejde_min between 0 and 5000),
  hoejde_max  integer check (hoejde_max between 0 and 5000),
  maaneder    smallint[] not null default '{}'
              check (maaneder <@ array[1,2,3,4,5,6,7,8,9,10,11,12]::smallint[]),
  farver      text[] not null default '{}'
              check (farver <@ array['hvid','gul','orange','roed','pink','lilla','blaa','groen']::text[]),
  lys         text[] not null default '{}'
              check (lys <@ array['sol','halvskygge','skygge']::text[]),
  bier        boolean not null default false,
  sommerfugle boolean not null default false,
  insekter    boolean not null default false,
  noter       text not null default '' check (char_length(noter) <= 3000),
  check (hoejde_min <= hoejde_max)
);

-- Hvem må rette? Kun e-mailadresser i denne tabel.
create table if not exists public.redaktoerer (email text primary key);
alter table public.redaktoerer enable row level security;
revoke all on public.redaktoerer from anon, authenticated;

create or replace function public.er_redaktoer() returns boolean
language sql stable security definer set search_path = ''
as $$
  select exists (select 1 from public.redaktoerer r
                 where lower(r.email) = lower(auth.jwt() ->> 'email'));
$$;
revoke all on function public.er_redaktoer() from public, anon;
grant execute on function public.er_redaktoer() to authenticated;

-- Adgang til planterne: alle må læse, kun redaktører må ændre.
alter table public.planter enable row level security;
revoke all on public.planter from anon, authenticated;
grant select on public.planter to anon, authenticated;
grant insert, update, delete on public.planter to authenticated;

drop policy if exists "alle kan se" on public.planter;
create policy "alle kan se" on public.planter for select to anon, authenticated using (true);
drop policy if exists "redaktoerer opretter" on public.planter;
create policy "redaktoerer opretter" on public.planter for insert to authenticated with check (public.er_redaktoer());
drop policy if exists "redaktoerer retter" on public.planter;
create policy "redaktoerer retter" on public.planter for update to authenticated using (public.er_redaktoer()) with check (public.er_redaktoer());
drop policy if exists "redaktoerer sletter" on public.planter;
create policy "redaktoerer sletter" on public.planter for delete to authenticated using (public.er_redaktoer());

-- Startplanter (indsættes kun, hvis tabellen er tom).
do $$
begin
  if not exists (select 1 from public.planter) then
    insert into public.planter (navn, latin, type, hoejde_min, hoejde_max, maaneder, farver, lys, bier, sommerfugle, insekter, noter) values
    ('Erantis', 'Eranthis hyemalis', 'loeg', 5, 10, array[2,3]::smallint[], array['gul']::text[], array['sol','halvskygge']::text[], true, false, true, 'Giftig.'),
    ('Almindelig fingerbøl', 'Digitalis purpurea', 'toaarig', 80, 150, array[6,7]::smallint[], array['pink','lilla','hvid']::text[], array['sol','halvskygge']::text[], true, false, false, 'Meget giftig.'),
    ('Hjortetrøst', 'Eupatorium cannabinum', 'staude', 80, 150, array[7,8,9]::smallint[], array['pink']::text[], array['sol','halvskygge']::text[], true, true, true, 'Trives i fugtig jord.'),
    ('Hjulkrone', 'Borago officinalis', 'enaarig', 40, 70, array[6,7,8,9]::smallint[], array['blaa']::text[], array['sol']::text[], true, false, true, 'Sår sig selv villigt.'),
    ('Julerose', 'Helleborus niger', 'staude', 20, 30, array[1,2,3,12]::smallint[], array['hvid']::text[], array['halvskygge']::text[], true, false, false, 'Giftig.'),
    ('Almindelig gedeblad (kaprifolie)', 'Lonicera periclymenum', 'slyng', 200, 500, array[6,7,8]::smallint[], array['gul','hvid']::text[], array['sol','halvskygge']::text[], true, true, true, 'Dufter om aftenen og besøges af natsværmere. Bærrene er giftige.'),
    ('Have-katteurt', 'Nepeta × faassenii', 'staude', 30, 50, array[5,6,7,8,9]::smallint[], array['lilla']::text[], array['sol']::text[], true, true, true, 'Klip tilbage efter første blomstring.'),
    ('Kornblomst', 'Centaurea cyanus', 'enaarig', 40, 80, array[6,7,8]::smallint[], array['blaa']::text[], array['sol']::text[], true, true, true, ''),
    ('Vår-krokus', 'Crocus vernus', 'loeg', 10, 15, array[3,4]::smallint[], array['lilla','hvid']::text[], array['sol','halvskygge']::text[], true, true, false, ''),
    ('Lavendel', 'Lavandula angustifolia', 'busk', 30, 60, array[6,7,8]::smallint[], array['lilla']::text[], array['sol']::text[], true, true, true, 'Vil have veldrænet jord.'),
    ('Lungeurt', 'Pulmonaria officinalis', 'staude', 20, 30, array[3,4,5]::smallint[], array['pink','blaa']::text[], array['halvskygge','skygge']::text[], true, false, false, ''),
    ('Morgenfrue', 'Calendula officinalis', 'enaarig', 30, 60, array[6,7,8,9,10]::smallint[], array['orange','gul']::text[], array['sol','halvskygge']::text[], true, false, true, ''),
    ('Purløg', 'Allium schoenoprasum', 'urt', 20, 40, array[5,6,7]::smallint[], array['lilla']::text[], array['sol','halvskygge']::text[], true, true, true, ''),
    ('Almindelig røllike', 'Achillea millefolium', 'staude', 20, 60, array[6,7,8,9]::smallint[], array['hvid']::text[], array['sol']::text[], true, true, true, ''),
    ('Sankthansurt', 'Hylotelephium spectabile', 'staude', 30, 60, array[8,9,10]::smallint[], array['pink']::text[], array['sol']::text[], true, true, true, ''),
    ('Purpursolhat', 'Echinacea purpurea', 'staude', 60, 100, array[7,8,9]::smallint[], array['pink']::text[], array['sol']::text[], true, true, true, ''),
    ('Solsikke', 'Helianthus annuus', 'enaarig', 50, 300, array[7,8,9]::smallint[], array['gul']::text[], array['sol']::text[], true, true, true, 'Vælg sorter med pollen af hensyn til bierne.'),
    ('Sommerfuglebusk', 'Buddleja davidii', 'busk', 150, 300, array[7,8,9]::smallint[], array['lilla','hvid']::text[], array['sol']::text[], true, true, true, 'Kan så sig selv. Klip visne blomster af.'),
    ('Stokrose', 'Alcea rosea', 'toaarig', 150, 250, array[7,8,9]::smallint[], array['pink','roed','hvid']::text[], array['sol']::text[], true, false, true, ''),
    ('Timian', 'Thymus vulgaris', 'urt', 10, 30, array[5,6,7]::smallint[], array['lilla','pink']::text[], array['sol']::text[], true, true, true, 'Vil have veldrænet jord.'),
    ('Vedbend', 'Hedera helix', 'slyng', 100, 1000, array[9,10,11]::smallint[], array['groen']::text[], array['sol','halvskygge','skygge']::text[], true, true, true, 'Blomstrer først på ældre planter. Giftig.'),
    ('Vintergæk', 'Galanthus nivalis', 'loeg', 10, 20, array[2,3]::smallint[], array['hvid']::text[], array['sol','halvskygge','skygge']::text[], true, false, false, 'Giftig.');
  end if;
end $$;
