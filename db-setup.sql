-- Fuel Tracker tables.
--
-- These live in the same Supabase project as Keeper (one login for both),
-- prefixed fuel_ so they sit apart from Keeper's tables. Every row belongs
-- to the user who created it, and row level security means nobody can see
-- or change anyone else's rows. Safe to run more than once.

create table if not exists fuel_vehicles (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null,
  registration text,
  fuel_type text not null default 'Petrol',
  created_at timestamptz not null default now()
);

-- One row per visit to the pump. MPG is worked out in the app between
-- consecutive full-tank fill-ups (odometer difference / litres put in since
-- the previous full tank). missed_previous marks that a fill-up before this
-- one wasn't logged, so the segment ending here can't give an accurate MPG.
create table if not exists fuel_fillups (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  vehicle_id uuid not null references fuel_vehicles(id) on delete cascade,
  date date not null,
  odometer numeric not null,
  litres numeric not null,
  total_cost numeric not null,
  full_tank boolean not null default true,
  missed_previous boolean not null default false,
  station text,
  notes text,
  created_at timestamptz not null default now()
);

create index if not exists fuel_fillups_vehicle_odometer_idx on fuel_fillups (vehicle_id, odometer);

alter table fuel_vehicles enable row level security;
alter table fuel_fillups enable row level security;

drop policy if exists "fuel_vehicles own rows" on fuel_vehicles;
create policy "fuel_vehicles own rows" on fuel_vehicles for all
  using (owner_id = auth.uid())
  with check (owner_id = auth.uid());

drop policy if exists "fuel_fillups own rows" on fuel_fillups;
create policy "fuel_fillups own rows" on fuel_fillups for all
  using (owner_id = auth.uid())
  with check (
    owner_id = auth.uid()
    and exists (select 1 from fuel_vehicles v where v.id = vehicle_id and v.owner_id = auth.uid())
  );

notify pgrst, 'reload schema';
