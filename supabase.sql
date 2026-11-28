begin;
create table public.pilotos (
 id uuid primary key references auth.users(id) on delete cascade,
 nombre text not null check(length(trim(nombre))>0),
 documento text not null check(documento ~ '^[0-9]{5,20}$'),
 creado timestamptz not null default now()
);
create table public.aeronaves (
 id uuid primary key default gen_random_uuid(),
 piloto_id uuid not null references public.pilotos(id),
 modelo text not null check(length(trim(modelo))>0),
 serie text not null default '',
 unique(piloto_id,modelo,serie), unique(id,piloto_id)
);
create table public.inspecciones (
 id uuid primary key default gen_random_uuid(),
 piloto_id uuid not null references public.pilotos(id),
 aeronave_id uuid not null,
 fecha date not null,
 lugar text not null check(length(trim(lugar))>0),
 estados text[] not null check(cardinality(estados)=10 and array_ndims(estados)=1 and array_position(estados,null) is null and estados <@ array['Conforme','No conforme']::text[]),
 observaciones text not null default '',
 resultado text generated always as (case when 'No conforme'=any(estados) then 'No apto' else 'Sin hallazgos en esta lista' end) stored,
 creado timestamptz not null default now(),
 foreign key(aeronave_id,piloto_id) references public.aeronaves(id,piloto_id)
);
alter table public.pilotos enable row level security;
alter table public.aeronaves enable row level security;
alter table public.inspecciones enable row level security;
revoke all on public.pilotos,public.aeronaves,public.inspecciones from anon,authenticated;
grant select,insert on public.pilotos,public.aeronaves,public.inspecciones to authenticated;
create policy piloto_lectura on public.pilotos for select to authenticated using(id=(select auth.uid()));
create policy piloto_alta on public.pilotos for insert to authenticated with check(id=(select auth.uid()));
create policy aeronave_lectura on public.aeronaves for select to authenticated using(piloto_id=(select auth.uid()));
create policy aeronave_alta on public.aeronaves for insert to authenticated with check(piloto_id=(select auth.uid()));
create policy inspeccion_lectura on public.inspecciones for select to authenticated using(piloto_id=(select auth.uid()));
create policy inspeccion_alta on public.inspecciones for insert to authenticated with check(piloto_id=(select auth.uid()));
create index inspecciones_piloto_fecha on public.inspecciones(piloto_id,fecha desc);
commit;
