-- Daba prototype: database schema, version 3 (28 Nov 2026)
-- Specs: specs/2026-11-2*/  ·  Rules: AGENTS.md  ·  Decisions: specs/decision-log.md
--
-- SAFE TO RE-RUN: on a fresh project it creates everything; on an existing Daba database (v1/v2) it
-- upgrades in place and KEEPS all studios, classes and bookings.
--
-- Security model:
--   * Row Level Security is ON for every table with NO policies: the publishable key cannot read or
--     write any table directly. Pages can only call the functions below.
--   * Accounts are Supabase Auth users (email + password). Owner functions check auth.uid() against
--     studio.owner_id; goers see only their own bookings. Creating a studio needs the invite code.
--   * Confirmations are sent by the Edge Function `notify` (supabase/functions/notify), triggered by a
--     Database Webhook on the booking table. Secrets live in Supabase, never in this repository.

create schema if not exists extensions;
create extension if not exists pgcrypto with schema extensions;

-- ---------- Tables (create, or upgrade in place) ----------
create table if not exists app_setting (
  key        text primary key,
  value_hash text not null
);

create table if not exists studio (
  id                uuid primary key default gen_random_uuid(),
  name              text not null check (length(name) between 2 and 80),
  address           text not null check (length(address) between 3 and 160),
  city              text not null default 'Casablanca' check (city in ('Casablanca','Rabat')),
  lat               double precision check (lat between 27 and 36),
  lng               double precision check (lng between -14 and -1),
  cancellation_rule text not null default 'Free cancellation up to 3 hours before class.' check (length(cancellation_rule) <= 200),
  owner_pin_hash    text,
  created_at        timestamptz not null default now()
);
alter table studio add column if not exists owner_id uuid references auth.users(id) on delete set null;
alter table studio add column if not exists notify_email boolean not null default true;
-- R17 (29 Nov, PROPOSED): Daba's fee, % of the class price, on every booking that came, didn't show, or cancelled late. Set by Daba, not by owners. Not charged in the pilot.
alter table studio add column if not exists daba_fee_pct numeric(4,1) not null default 15 check (daba_fee_pct between 0 and 50);
-- R17: free cancellation until this many hours before class; later counts as a late cancellation (charged).
alter table studio add column if not exists cancel_cutoff_hours int not null default 3 check (cancel_cutoff_hours between 0 and 48);
alter table studio alter column owner_pin_hash drop not null;            -- v3: PINs replaced by accounts
create index if not exists studio_owner on studio(owner_id);

create table if not exists released_class (
  id             uuid primary key default gen_random_uuid(),
  studio_id      uuid not null references studio(id) on delete cascade,
  starts_at      timestamptz not null,
  duration_min   int not null default 50 check (duration_min between 15 and 240),
  category       text not null default 'other'
                 check (category in ('reformer','pilates','yoga','barre','boxing','hyrox','dance','other')),
  class_type     text not null check (length(class_type) between 2 and 60),
  instructor     text not null check (length(instructor) between 1 and 60),
  price_mad      numeric(8,2) not null check (price_mad > 0 and price_mad <= 5000),
  seats_released int not null check (seats_released between 0 and 50),
  status         text not null default 'open' check (status in ('open','withdrawn')),
  listed         boolean not null default true
);

alter table released_class add column if not exists created_at timestamptz not null default now();   -- R20: still releasing after week one
alter table released_class add column if not exists nudged_at timestamptz;                               -- R19: "mark who came" email sent

create table if not exists booking (
  id           uuid primary key default gen_random_uuid(),
  class_id     uuid not null references released_class(id) on delete cascade,
  first_name   text not null,
  phone        text not null,
  payment      text not null default 'studio' check (payment in ('studio','card_demo')),
  status       text not null default 'booked' check (status in ('booked','cancelled','attended','no_show')),
  booked_at    timestamptz not null default now(),
  cancel_token uuid not null default gen_random_uuid()
);
alter table booking add column if not exists user_id uuid references auth.users(id) on delete set null;  -- v3: goer account (optional)
alter table booking add column if not exists email text check (email is null or email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$');
alter table booking add column if not exists cancelled_at timestamptz;                                  -- R17: when it was cancelled
alter table booking add column if not exists cancelled_late boolean not null default false;             -- R17: after the studio's cutoff (fixed at cancel time)
alter table booking add column if not exists feedback text check (feedback in ('yes','no'));                -- R21: come back at full price?
alter table booking add column if not exists feedback_note text check (length(feedback_note) <= 300);
alter table booking add column if not exists feedback_at timestamptz;
alter table booking add column if not exists thanked_at timestamptz;                                     -- R21: thank-you email sent
create unique index if not exists one_active_booking_per_phone on booking (class_id, phone) where status <> 'cancelled';
create index if not exists booking_user on booking(user_id);

create table if not exists profile (                       -- v3: goer details, one per account
  id         uuid primary key references auth.users(id) on delete cascade,
  first_name text check (first_name is null or length(first_name) between 1 and 40),
  phone      text,
  updated_at timestamptz not null default now()
);

create table if not exists notification_log (              -- v3: every message the system sends (R15)
  id         bigint generated always as identity primary key,
  booking_id uuid references booking(id) on delete cascade,
  event      text not null,          -- booked / cancelled
  audience   text not null,          -- goer / owner
  channel    text not null,          -- email / whatsapp
  status     text not null,          -- sent / skipped / failed
  detail     text,
  created_at timestamptz not null default now()
);

create table if not exists waitlist (                       -- R24: people waiting for a full class
  id          uuid primary key default gen_random_uuid(),
  class_id    uuid not null references released_class(id) on delete cascade,
  first_name  text not null check (length(first_name) between 1 and 40),
  phone       text not null,
  email       text not null check (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
  created_at  timestamptz not null default now(),
  notified_at timestamptz,
  unique (class_id, phone)
);

create table if not exists team_member (                    -- R20: who can open the pilot dashboard (add rows in the SQL editor)
  email text primary key
);

-- Legacy v1/v2 table: drop if it still exists (newcomers rule removed 28 Nov)
drop table if exists member cascade;

alter table app_setting      enable row level security;
alter table studio           enable row level security;
alter table released_class   enable row level security;
alter table booking          enable row level security;
alter table profile          enable row level security;
alter table notification_log enable row level security;
alter table waitlist         enable row level security;
alter table team_member      enable row level security;
-- No policies on purpose: direct table access is denied to anon and authenticated users.

-- ---------- Remove every previous version of the functions (signatures changed in v3) ----------
do $$ declare f record; begin
  for f in select p.oid::regprocedure as sig from pg_proc p join pg_namespace n on n.oid = p.pronamespace
           where n.nspname = 'public' and p.proname in ('normalize_phone','seats_taken','owner_ok','class_json','get_class',
             'list_open_classes','check_offer','book_seat','my_booking','my_bookings','cancel_booking','owner_signup','create_studio',
             'my_studios','my_profile','save_profile','owner_studio','owner_update_studio','owner_release','owner_import_classes',
             'owner_withdraw','owner_set_listed','owner_member','owner_classes','owner_bookings','owner_mark','owner_summary',
             'notification_payload','log_notification','is_first_visit','give_feedback','join_waitlist','claim_waitlist',
             'claim_attendance_nudges','class_nudge_payload','claim_thanks','pilot_metrics','is_team')
  loop execute 'drop function if exists ' || f.sig || ' cascade'; end loop;
end $$;

-- ---------- Helpers (not callable from the web) ----------
create function normalize_phone(p text) returns text
language plpgsql immutable as $$
declare d text;
begin
  if p is null then return null; end if;
  d := regexp_replace(p, '[^0-9]', '', 'g');
  if d like '00%' then d := substr(d, 3); end if;
  if length(d) = 10 and d like '0%' then d := '212' || substr(d, 2); end if;
  if length(d) < 9 or length(d) > 15 then return null; end if;
  return d;
end $$;

create function seats_taken(p_class uuid) returns int
language sql stable as $$
  select count(*)::int from booking where class_id = p_class and status <> 'cancelled'
$$;

-- Owner check: the signed-in account owns this studio.
create function owner_ok(p_studio uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select auth.uid() is not null and exists (select 1 from studio where id = p_studio and owner_id = auth.uid())
$$;

create function class_json(c released_class, s studio) returns json
language sql stable set search_path = public as $$
  select json_build_object(
    'id', c.id, 'starts_at', c.starts_at, 'duration_min', c.duration_min, 'category', c.category,
    'class_type', c.class_type, 'instructor', c.instructor, 'price_mad', c.price_mad,
    'seats_left', greatest(c.seats_released - seats_taken(c.id), 0), 'seats_released', c.seats_released,
    'studio_id', s.id, 'studio', s.name, 'address', s.address, 'city', s.city, 'lat', s.lat, 'lng', s.lng,
    'cancellation_rule', s.cancellation_rule)
$$;

-- R17: a booking is a first visit when nobody with the same phone was marked attended at this studio
-- in an earlier class (or earlier in the same class). No-shows and cancellations are not visits.
create function is_first_visit(p_booking uuid) returns boolean
language sql stable set search_path = public as $$
  select not exists (
    select 1 from booking b join released_class c on c.id = b.class_id
    join booking b2 on b2.phone = b.phone and b2.id <> b.id and b2.status = 'attended'
    join released_class c2 on c2.id = b2.class_id and c2.studio_id = c.studio_id
    where b.id = p_booking
      and (c2.starts_at < c.starts_at or (c2.starts_at = c.starts_at and b2.booked_at < b.booked_at)))
$$;

-- ---------- Public functions (anyone, signed in or not) ----------
create function get_class(p_class uuid) returns json
language sql stable security definer set search_path = public as $$
  select (class_json(c, s)::jsonb || jsonb_build_object('status',
            case when c.status = 'withdrawn' then 'withdrawn'
                 when c.starts_at <= now() then 'past'
                 when seats_taken(c.id) >= c.seats_released then 'full'
                 else 'open' end))::json
  from released_class c join studio s on s.id = c.studio_id where c.id = p_class
$$;

create function list_open_classes(p_city text default null, p_days int default 7, p_category text default null) returns json
language sql stable security definer set search_path = public as $$
  select coalesce(json_agg(class_json(c, s) order by c.starts_at), '[]'::json)
  from released_class c join studio s on s.id = c.studio_id
  where c.listed and c.status = 'open' and c.starts_at > now()
    and c.starts_at < now() + make_interval(days => least(greatest(coalesce(p_days, 7), 1), 31))
    and seats_taken(c.id) < c.seats_released
    and s.lat is not null and s.lng is not null
    and (p_city is null or s.city = p_city)
    and (p_category is null or c.category = p_category)
$$;

-- R3–R6, R10, R16: book one class. Signed in → linked to the account and its email; guest → optional email.
create function book_seat(p_class uuid, p_first_name text, p_phone text, p_payment text default 'studio', p_email text default null) returns json
language plpgsql volatile security definer set search_path = public as $$
declare ph text := normalize_phone(p_phone); c released_class; s studio; b booking; em text;
begin
  if coalesce(trim(p_first_name), '') = '' or length(trim(p_first_name)) > 40 then
    return json_build_object('ok', false, 'code', 'missing_name'); end if;
  if ph is null then return json_build_object('ok', false, 'code', 'invalid_phone'); end if;
  if coalesce(p_payment, 'studio') not in ('studio','card_demo') then
    return json_build_object('ok', false, 'code', 'bad_payment'); end if;
  em := lower(nullif(trim(coalesce(p_email, '')), ''));
  if em is null and auth.uid() is not null then select lower(email) into em from auth.users where id = auth.uid(); end if;
  if em is not null and em !~* '^[^@\s]+@[^@\s]+\.[^@\s]+$' then return json_build_object('ok', false, 'code', 'invalid_email'); end if;
  select * into c from released_class where id = p_class for update;      -- concurrent bookings queue here (R5)
  if not found then return json_build_object('ok', false, 'code', 'not_found'); end if;
  if c.status <> 'open' then return json_build_object('ok', false, 'code', 'withdrawn'); end if;
  if c.starts_at <= now() then return json_build_object('ok', false, 'code', 'past'); end if;
  if exists (select 1 from booking where class_id = c.id and phone = ph and status <> 'cancelled') then
    return json_build_object('ok', false, 'code', 'already_booked'); end if;
  if seats_taken(c.id) >= c.seats_released then return json_build_object('ok', false, 'code', 'full'); end if;

  insert into booking (class_id, first_name, phone, payment, user_id, email)
  values (c.id, trim(p_first_name), ph, coalesce(p_payment, 'studio'), auth.uid(), em) returning * into b;
  if auth.uid() is not null then          -- remember details for next time
    insert into profile (id, first_name, phone) values (auth.uid(), b.first_name, ph)
    on conflict (id) do update set first_name = excluded.first_name, phone = excluded.phone, updated_at = now();
  end if;
  select * into s from studio where id = c.studio_id;
  return json_build_object('ok', true, 'code', 'booked', 'booking_id', b.id, 'cancel_token', b.cancel_token,
    'confirmation', (class_json(c, s)::jsonb || jsonb_build_object('first_name', b.first_name, 'payment', b.payment,
                     'email', b.email))::json);
end $$;

create function my_booking(p_token uuid) returns json
language sql stable security definer set search_path = public as $$
  select (class_json(c, s)::jsonb || jsonb_build_object('status', b.status, 'payment', b.payment,
          'first_name', b.first_name, 'token', b.cancel_token, 'feedback', b.feedback, 'feedback_note', b.feedback_note))::json
  from booking b join released_class c on c.id = b.class_id join studio s on s.id = c.studio_id
  where b.cancel_token = p_token
$$;

create function cancel_booking(p_token uuid) returns json
language plpgsql volatile security definer set search_path = public as $$
declare b booking; c released_class; s studio;
begin
  select * into b from booking where cancel_token = p_token and status = 'booked' for update;
  if not found then return json_build_object('ok', false, 'code', 'not_found'); end if;
  select * into c from released_class where id = b.class_id;
  if c.starts_at <= now() then return json_build_object('ok', false, 'code', 'past'); end if;   -- R17: no cancelling after start
  select * into s from studio where id = c.studio_id;
  update booking set status = 'cancelled', cancelled_at = now(),
    cancelled_late = now() > c.starts_at - make_interval(hours => s.cancel_cutoff_hours)
  where id = b.id returning * into b;
  return json_build_object('ok', true, 'code', 'cancelled', 'late', b.cancelled_late);
end $$;

-- ---------- Signed-in goer ----------
create function my_profile() returns json
language sql stable security definer set search_path = public as $$
  select json_build_object('ok', auth.uid() is not null,
    'email', (select email from auth.users where id = auth.uid()),
    'first_name', p.first_name, 'phone', p.phone)
  from (select 1) x left join profile p on p.id = auth.uid()
$$;

create function save_profile(p_first_name text, p_phone text) returns json
language plpgsql volatile security definer set search_path = public as $$
declare ph text := normalize_phone(p_phone);
begin
  if auth.uid() is null then return json_build_object('ok', false, 'code', 'not_signed_in'); end if;
  if coalesce(trim(p_first_name), '') = '' or length(trim(p_first_name)) > 40 then return json_build_object('ok', false, 'code', 'missing_name'); end if;
  if p_phone is not null and trim(p_phone) <> '' and ph is null then return json_build_object('ok', false, 'code', 'invalid_phone'); end if;
  insert into profile (id, first_name, phone) values (auth.uid(), trim(p_first_name), ph)
  on conflict (id) do update set first_name = excluded.first_name, phone = excluded.phone, updated_at = now();
  return json_build_object('ok', true, 'code', 'saved');
end $$;

-- Bookings of the signed-in goer, on any device (R16).
create function my_bookings() returns json
language sql stable security definer set search_path = public as $$
  select coalesce(json_agg((class_json(c, s)::jsonb || jsonb_build_object('status', b.status, 'payment', b.payment,
           'first_name', b.first_name, 'token', b.cancel_token))::json order by c.starts_at desc), '[]'::json)
  from booking b join released_class c on c.id = b.class_id join studio s on s.id = c.studio_id
  where auth.uid() is not null and b.user_id = auth.uid()
$$;

-- ---------- Signed-in owner ----------
-- R11: an account creates its studio with the invite code the team gives to pilot studios.
create function create_studio(p_invite text, p_name text, p_address text, p_city text) returns json
language plpgsql volatile security definer set search_path = public, extensions as $$
declare sid uuid;
begin
  if auth.uid() is null then return json_build_object('ok', false, 'code', 'not_signed_in'); end if;
  if not exists (select 1 from app_setting where key = 'owner_invite' and value_hash = crypt(coalesce(p_invite,''), value_hash)) then
    return json_build_object('ok', false, 'code', 'bad_invite'); end if;
  if (select count(*) from studio where owner_id = auth.uid()) >= 3 then return json_build_object('ok', false, 'code', 'too_many_studios'); end if;
  if length(trim(coalesce(p_name,''))) < 2 then return json_build_object('ok', false, 'code', 'missing_name'); end if;
  if length(trim(coalesce(p_address,''))) < 3 then return json_build_object('ok', false, 'code', 'missing_address'); end if;
  if p_city not in ('Casablanca','Rabat') then return json_build_object('ok', false, 'code', 'bad_city'); end if;
  insert into studio (name, address, city, owner_id) values (trim(p_name), trim(p_address), p_city, auth.uid()) returning id into sid;
  return json_build_object('ok', true, 'code', 'created', 'studio_id', sid);
end $$;

create function my_studios() returns json
language sql stable security definer set search_path = public as $$
  select coalesce(json_agg(json_build_object('id', id, 'name', name, 'city', city) order by created_at), '[]'::json)
  from studio where auth.uid() is not null and owner_id = auth.uid()
$$;

create function owner_studio(p_studio uuid) returns json
language plpgsql stable security definer set search_path = public as $$
declare s studio;
begin
  if not owner_ok(p_studio) then return json_build_object('ok', false, 'code', 'not_owner'); end if;
  select * into s from studio where id = p_studio;
  return json_build_object('ok', true, 'studio', json_build_object('id', s.id, 'name', s.name, 'address', s.address,
    'city', s.city, 'lat', s.lat, 'lng', s.lng, 'cancellation_rule', s.cancellation_rule, 'notify_email', s.notify_email,
    'owner_email', (select email from auth.users where id = s.owner_id)));
end $$;

create function owner_update_studio(p_studio uuid, p_name text, p_address text, p_city text,
  p_lat double precision, p_lng double precision, p_cancellation_rule text, p_notify_email boolean default true) returns json
language plpgsql volatile security definer set search_path = public as $$
begin
  if not owner_ok(p_studio) then return json_build_object('ok', false, 'code', 'not_owner'); end if;
  if p_city not in ('Casablanca','Rabat') then return json_build_object('ok', false, 'code', 'bad_city'); end if;
  if p_lat is not null and (p_lat not between 27 and 36 or p_lng not between -14 and -1) then
    return json_build_object('ok', false, 'code', 'bad_location'); end if;
  if length(trim(coalesce(p_name,''))) < 2 or length(trim(coalesce(p_address,''))) < 3 then
    return json_build_object('ok', false, 'code', 'missing_name'); end if;
  update studio set name = trim(p_name), address = trim(p_address), city = p_city, lat = p_lat, lng = p_lng,
    cancellation_rule = coalesce(nullif(trim(p_cancellation_rule), ''), cancellation_rule),
    notify_email = coalesce(p_notify_email, true)
  where id = p_studio;
  return json_build_object('ok', true, 'code', 'saved');
end $$;

create function owner_release(p_studio uuid, p_starts_at timestamptz, p_class_type text, p_instructor text,
  p_price_mad numeric, p_seats int, p_listed boolean default true, p_category text default 'other', p_duration_min int default 50,
  p_weeks int default 1) returns json
language plpgsql volatile security definer set search_path = public as $$
declare cid uuid; ids uuid[] := '{}'; i int;
begin
  if not owner_ok(p_studio) then return json_build_object('ok', false, 'code', 'not_owner'); end if;
  if p_price_mad is null or p_price_mad <= 0 or p_price_mad > 5000 then return json_build_object('ok', false, 'code', 'invalid_price'); end if;
  if p_seats is null or p_seats < 1 or p_seats > 50 then return json_build_object('ok', false, 'code', 'invalid_seats'); end if;
  if p_starts_at is null or p_starts_at <= now() then return json_build_object('ok', false, 'code', 'past'); end if;
  if coalesce(p_category,'other') not in ('reformer','pilates','yoga','barre','boxing','hyrox','dance','other') then
    return json_build_object('ok', false, 'code', 'bad_category'); end if;
  if coalesce(p_duration_min, 50) not between 15 and 240 then return json_build_object('ok', false, 'code', 'bad_duration'); end if;
  if length(trim(coalesce(p_class_type,''))) < 2 or length(trim(coalesce(p_instructor,''))) < 1 then
    return json_build_object('ok', false, 'code', 'missing_name'); end if;
  if coalesce(p_weeks, 1) not between 1 and 12 then return json_build_object('ok', false, 'code', 'bad_weeks'); end if;
  for i in 0 .. coalesce(p_weeks, 1) - 1 loop      -- R23: one class per week, each withdrawable on its own
    insert into released_class (studio_id, starts_at, class_type, instructor, price_mad, seats_released, listed, category, duration_min)
    values (p_studio, p_starts_at + make_interval(days => 7 * i), trim(p_class_type), trim(p_instructor), p_price_mad, p_seats,
            coalesce(p_listed, true), coalesce(p_category, 'other'), coalesce(p_duration_min, 50)) returning id into cid;
    ids := ids || cid;
  end loop;
  return json_build_object('ok', true, 'code', 'released', 'class_id', ids[1], 'class_ids', to_json(ids), 'weeks', coalesce(p_weeks, 1));
end $$;

-- R13: import a schedule (rows parsed from Excel/CSV in the page). All rows saved, or none.
create function owner_import_classes(p_studio uuid, p_rows jsonb, p_commit boolean default false) returns json
language plpgsql volatile security definer set search_path = public as $$
declare r jsonb; i int := 0; errs jsonb := '[]'::jsonb; ok_rows jsonb := '[]'::jsonb;
        d date; tm time; ts timestamptz; price numeric; seats int; dur int; cat text; typ text; coach text; listed boolean;
        seen text[] := '{}'; k text; row_errs jsonb;
begin
  if not owner_ok(p_studio) then return json_build_object('ok', false, 'code', 'not_owner'); end if;
  if jsonb_typeof(p_rows) <> 'array' or jsonb_array_length(p_rows) = 0 then return json_build_object('ok', false, 'code', 'empty'); end if;
  if jsonb_array_length(p_rows) > 200 then return json_build_object('ok', false, 'code', 'too_many_rows'); end if;
  for r in select * from jsonb_array_elements(p_rows) loop
    i := i + 1; row_errs := '[]'::jsonb; d := null; tm := null;
    begin d := (r->>'date')::date; exception when others then d := null; end;
    if d is null then row_errs := row_errs || jsonb_build_object('row', i, 'field', 'date', 'code', 'bad_date'); end if;
    begin tm := (r->>'time')::time; exception when others then tm := null; end;
    if tm is null then row_errs := row_errs || jsonb_build_object('row', i, 'field', 'time', 'code', 'bad_time'); end if;
    if d is not null and tm is not null then
      ts := (d + tm) at time zone 'UTC' - interval '1 hour';       -- Morocco UTC+1 (see tech-stack limits)
      if ts <= now() then row_errs := row_errs || jsonb_build_object('row', i, 'field', 'date', 'code', 'past'); end if;
    end if;
    typ := trim(coalesce(r->>'class_type', ''));
    if length(typ) < 2 or length(typ) > 60 then row_errs := row_errs || jsonb_build_object('row', i, 'field', 'class_type', 'code', 'missing'); end if;
    coach := trim(coalesce(r->>'coach', ''));
    if length(coach) < 1 or length(coach) > 60 then row_errs := row_errs || jsonb_build_object('row', i, 'field', 'coach', 'code', 'missing'); end if;
    begin price := (r->>'price')::numeric; exception when others then price := null; end;
    if price is null or price <= 0 or price > 5000 then row_errs := row_errs || jsonb_build_object('row', i, 'field', 'price', 'code', 'bad_price'); end if;
    begin seats := (r->>'seats')::int; exception when others then seats := null; end;
    if seats is null or seats < 1 or seats > 50 then row_errs := row_errs || jsonb_build_object('row', i, 'field', 'seats', 'code', 'bad_seats'); end if;
    begin dur := coalesce(nullif(r->>'duration', '')::int, 50); exception when others then dur := null; end;
    if dur is null or dur not between 15 and 240 then row_errs := row_errs || jsonb_build_object('row', i, 'field', 'duration', 'code', 'bad_duration'); end if;
    cat := lower(coalesce(nullif(trim(r->>'category'), ''), 'other'));
    if cat not in ('reformer','pilates','yoga','barre','boxing','hyrox','dance','other') then
      row_errs := row_errs || jsonb_build_object('row', i, 'field', 'category', 'code', 'bad_category'); end if;
    listed := lower(coalesce(nullif(trim(r->>'show_on_map'), ''), 'yes')) in ('yes','oui','true','1','y','o');
    if jsonb_array_length(row_errs) = 0 then
      k := ts::text || '|' || lower(typ);
      if k = any(seen) or exists (select 1 from released_class where studio_id = p_studio and starts_at = ts
                                  and lower(class_type) = lower(typ) and status = 'open') then
        row_errs := row_errs || jsonb_build_object('row', i, 'field', 'date', 'code', 'duplicate');
      end if;
      seen := seen || k;
    end if;
    if jsonb_array_length(row_errs) = 0 then
      ok_rows := ok_rows || jsonb_build_object('ts', ts, 'typ', typ, 'coach', coach, 'price', price, 'seats', seats,
                                               'dur', dur, 'cat', cat, 'listed', listed);
    else errs := errs || row_errs; end if;
  end loop;
  if p_commit and jsonb_array_length(errs) = 0 then
    insert into released_class (studio_id, starts_at, class_type, instructor, price_mad, seats_released, listed, category, duration_min)
    select p_studio, (x->>'ts')::timestamptz, x->>'typ', x->>'coach', (x->>'price')::numeric, (x->>'seats')::int,
           (x->>'listed')::boolean, x->>'cat', (x->>'dur')::int
    from jsonb_array_elements(ok_rows) x;
  end if;
  return json_build_object('ok', jsonb_array_length(errs) = 0, 'code',
    case when jsonb_array_length(errs) > 0 then 'row_errors' when p_commit then 'imported' else 'valid' end,
    'rows', i, 'valid_rows', jsonb_array_length(ok_rows), 'imported', case when p_commit and jsonb_array_length(errs) = 0 then i else 0 end,
    'errors', errs);
end $$;

create function owner_withdraw(p_class uuid) returns json
language plpgsql volatile security definer set search_path = public as $$
declare c released_class; taken int;
begin
  select * into c from released_class where id = p_class for update;
  if not found or not owner_ok(c.studio_id) then return json_build_object('ok', false, 'code', 'not_owner'); end if;
  taken := seats_taken(c.id);
  update released_class set seats_released = taken, status = 'withdrawn' where id = c.id;
  return json_build_object('ok', true, 'code', 'withdrawn', 'seats_kept', taken, 'seats_withdrawn', c.seats_released - taken);
end $$;

create function owner_set_listed(p_class uuid, p_listed boolean) returns json
language plpgsql volatile security definer set search_path = public as $$
declare c released_class;
begin
  select * into c from released_class where id = p_class;
  if not found or not owner_ok(c.studio_id) then return json_build_object('ok', false, 'code', 'not_owner'); end if;
  update released_class set listed = coalesce(p_listed, false) where id = c.id;
  return json_build_object('ok', true, 'code', case when p_listed then 'listed' else 'unlisted' end);
end $$;

create function owner_classes(p_studio uuid) returns json
language plpgsql stable security definer set search_path = public as $$
begin
  if not owner_ok(p_studio) then return json_build_object('ok', false, 'code', 'not_owner'); end if;
  return json_build_object('ok', true, 'classes', coalesce((
    select json_agg(json_build_object('id', c.id, 'starts_at', c.starts_at, 'duration_min', c.duration_min,
      'category', c.category, 'class_type', c.class_type, 'instructor', c.instructor, 'price_mad', c.price_mad,
      'seats_released', c.seats_released, 'seats_taken', seats_taken(c.id), 'status', c.status, 'listed', c.listed)
      order by c.starts_at)
    from released_class c where c.studio_id = p_studio), '[]'::json));
end $$;

-- Owner sees first name, last 3 digits, payment choice and whether a confirmation went out.
create function owner_bookings(p_class uuid) returns json
language plpgsql stable security definer set search_path = public as $$
declare c released_class;
begin
  select * into c from released_class where id = p_class;
  if not found or not owner_ok(c.studio_id) then return json_build_object('ok', false, 'code', 'not_owner'); end if;
  return json_build_object('ok', true, 'bookings', coalesce((
    select json_agg(json_build_object('id', b.id, 'first_name', b.first_name, 'phone_end', right(b.phone, 3),
      'payment', b.payment, 'status', b.status, 'has_account', b.user_id is not null,
      'first_visit', is_first_visit(b.id),
      'confirmed_by', (select string_agg(distinct channel, ',') from notification_log n
                       where n.booking_id = b.id and n.audience = 'goer' and n.status = 'sent'))
      order by b.booked_at)
    from booking b where b.class_id = p_class and b.status <> 'cancelled'), '[]'::json));
end $$;

create function owner_mark(p_booking uuid, p_status text) returns json
language plpgsql volatile security definer set search_path = public as $$
declare sid uuid; cur text;
begin
  select c.studio_id, b.status into sid, cur from booking b join released_class c on c.id = b.class_id where b.id = p_booking;
  if sid is null or not owner_ok(sid) then return json_build_object('ok', false, 'code', 'not_owner'); end if;
  if p_status not in ('attended','no_show') then return json_build_object('ok', false, 'code', 'bad_status'); end if;
  if cur = 'cancelled' then return json_build_object('ok', false, 'code', 'cancelled'); end if;
  update booking set status = p_status where id = p_booking;
  return json_build_object('ok', true, 'code', p_status);
end $$;

create function owner_summary(p_studio uuid, p_day date) returns json
language plpgsql stable security definer set search_path = public as $$
declare wk date := date_trunc('week', p_day)::date;
        pct numeric := (select daba_fee_pct from studio where id = p_studio);
        cut int := (select cancel_cutoff_hours from studio where id = p_studio);
begin
  if not owner_ok(p_studio) then return json_build_object('ok', false, 'code', 'not_owner'); end if;
  return (
    with cls as (select * from released_class
                 where studio_id = p_studio and starts_at >= wk and starts_at < wk + 7),
         per as (select c.id, c.starts_at, c.class_type, c.price_mad, c.seats_released as released,
                   count(b.*) filter (where b.status <> 'cancelled') as booked,
                   count(b.*) filter (where b.status = 'attended') as attended,
                   count(b.*) filter (where b.status = 'no_show') as no_show,
                   count(b.*) filter (where b.status = 'cancelled' and b.cancelled_late) as late_cancel,
                   count(b.*) filter (where b.status = 'attended' and is_first_visit(b.id)) as first_visits,
                   count(b.*) filter (where b.status = 'attended' and not is_first_visit(b.id)) as came_back
                 from cls c left join booking b on b.class_id = c.id
                 group by c.id, c.starts_at, c.class_type, c.price_mad, c.seats_released),
         fee as (select *, attended * price_mad as revenue_mad,
                   attended + no_show + late_cancel as charged,
                   round((attended + no_show + late_cancel) * price_mad * pct / 100, 2) as daba_fee_mad from per)
    select json_build_object('ok', true, 'week_start', wk, 'cancel_cutoff_hours', cut,
      'totals', json_build_object(
        'released', coalesce(sum(released),0), 'booked', coalesce(sum(booked),0),
        'attended', coalesce(sum(attended),0), 'no_show', coalesce(sum(no_show),0),
        'late_cancel', coalesce(sum(late_cancel),0), 'charged', coalesce(sum(charged),0),
        'revenue_mad', coalesce(sum(revenue_mad),0),
        'first_visits', coalesce(sum(first_visits),0), 'came_back', coalesce(sum(came_back),0), 'fee_pct', pct,
        'daba_fee_mad', coalesce(sum(daba_fee_mad),0),
        'you_keep_mad', coalesce(sum(revenue_mad - daba_fee_mad),0)),
      'classes', coalesce(json_agg(json_build_object('id', id, 'starts_at', starts_at, 'class_type', class_type,
        'released', released, 'booked', booked, 'attended', attended, 'no_show', no_show,
        'late_cancel', late_cancel, 'charged', charged, 'revenue_mad', revenue_mad, 'first_visits', first_visits, 'came_back', came_back, 'daba_fee_mad', daba_fee_mad,
        'you_keep_mad', revenue_mad - daba_fee_mad) order by starts_at), '[]'::json))
    from fee);
end $$;

-- ---------- Server-only (Edge Function `notify`, service role) ----------
-- R15: everything one confirmation needs, for one booking. Never callable from the web.
create function notification_payload(p_booking uuid) returns json
language sql stable security definer set search_path = public as $$
  select json_build_object(
    'booking', json_build_object('id', b.id, 'first_name', b.first_name, 'phone', b.phone, 'email', b.email,
                                 'payment', b.payment, 'status', b.status, 'token', b.cancel_token),
    'class', json_build_object('id', c.id, 'class_type', c.class_type, 'instructor', c.instructor, 'starts_at', c.starts_at,
                               'duration_min', c.duration_min, 'price_mad', c.price_mad, 'seats_left', greatest(c.seats_released - seats_taken(c.id), 0)),
    'studio', json_build_object('id', s.id, 'name', s.name, 'address', s.address, 'lat', s.lat, 'lng', s.lng,
                                'cancellation_rule', s.cancellation_rule, 'notify_email', s.notify_email,
                                'owner_email', (select email from auth.users where id = s.owner_id)),
    'next_classes', coalesce((select json_agg(x) from (                     -- R22: up to 3 upcoming open classes at this studio
        select json_build_object('id', n.id, 'class_type', n.class_type, 'starts_at', n.starts_at, 'price_mad', n.price_mad) x
        from released_class n where n.studio_id = s.id and n.status = 'open' and n.listed and n.starts_at > now()
          and n.id <> c.id and seats_taken(n.id) < n.seats_released
        order by n.starts_at limit 3) q), '[]'::json))
  from booking b join released_class c on c.id = b.class_id join studio s on s.id = c.studio_id
  where b.id = p_booking
$$;

create function log_notification(p_booking uuid, p_event text, p_audience text, p_channel text, p_status text, p_detail text) returns void
language sql volatile security definer set search_path = public as $$
  insert into notification_log (booking_id, event, audience, channel, status, detail)
  values (p_booking, p_event, p_audience, p_channel, p_status, left(p_detail, 300))
$$;

-- ---------- R19–R24: pilot features ----------
-- R21: one-question feedback ("come back at full price?") from the goer's ticket link. Only people who came.
create function give_feedback(p_token uuid, p_answer text, p_note text default null) returns json
language plpgsql volatile security definer set search_path = public as $$
declare b booking;
begin
  if p_answer is null or p_answer not in ('yes','no') then return json_build_object('ok', false, 'code', 'bad_answer'); end if;
  select * into b from booking where cancel_token = p_token for update;
  if not found then return json_build_object('ok', false, 'code', 'not_found'); end if;
  if b.status <> 'attended' then return json_build_object('ok', false, 'code', 'not_attended'); end if;
  update booking set feedback = p_answer, feedback_at = now(),
    feedback_note = coalesce(nullif(left(trim(coalesce(p_note, '')), 300), ''), feedback_note)
  where id = b.id;
  return json_build_object('ok', true, 'feedback', p_answer);
end $$;

-- R24: join the waitlist of a full class (email needed: messages are email only).
create function join_waitlist(p_class uuid, p_first_name text, p_phone text, p_email text) returns json
language plpgsql volatile security definer set search_path = public as $$
declare ph text := normalize_phone(p_phone); c released_class; em text := lower(trim(coalesce(p_email, ''))); pos int;
begin
  if coalesce(trim(p_first_name), '') = '' or length(trim(p_first_name)) > 40 then return json_build_object('ok', false, 'code', 'missing_name'); end if;
  if ph is null then return json_build_object('ok', false, 'code', 'invalid_phone'); end if;
  if em !~* '^[^@\s]+@[^@\s]+\.[^@\s]+$' then return json_build_object('ok', false, 'code', 'bad_email'); end if;
  select * into c from released_class where id = p_class;
  if not found or c.status <> 'open' then return json_build_object('ok', false, 'code', 'not_found'); end if;
  if c.starts_at <= now() then return json_build_object('ok', false, 'code', 'past'); end if;
  if exists (select 1 from booking where class_id = c.id and phone = ph and status <> 'cancelled') then
    return json_build_object('ok', false, 'code', 'already_booked'); end if;
  if seats_taken(c.id) < c.seats_released then return json_build_object('ok', false, 'code', 'open'); end if;
  if exists (select 1 from waitlist where class_id = c.id and phone = ph) then return json_build_object('ok', false, 'code', 'already_waiting'); end if;
  insert into waitlist (class_id, first_name, phone, email) values (c.id, trim(p_first_name), ph, em);
  select count(*) into pos from waitlist where class_id = c.id and notified_at is null;
  return json_build_object('ok', true, 'code', 'waitlisted', 'position', pos);
end $$;

-- R24 (server only): when a seat is free, pick the next waiting person once (marked in the same step).
create function claim_waitlist(p_class uuid) returns json
language plpgsql volatile security definer set search_path = public as $$
declare c released_class; w waitlist;
begin
  select * into c from released_class where id = p_class for update;
  if not found or c.status <> 'open' or c.starts_at <= now() or seats_taken(c.id) >= c.seats_released then return null; end if;
  select * into w from waitlist x where x.class_id = c.id and x.notified_at is null
    and not exists (select 1 from booking b where b.class_id = c.id and b.phone = x.phone and b.status <> 'cancelled')
    order by x.created_at, x.id limit 1 for update skip locked;
  if not found then return null; end if;
  update waitlist set notified_at = now() where id = w.id;
  return json_build_object('first_name', w.first_name, 'email', w.email, 'class_id', c.id, 'class_type', c.class_type,
    'starts_at', c.starts_at, 'studio', (select name from studio where id = c.studio_id));
end $$;

-- R19 (server only): classes that ended 1 h+ ago (within 3 days) with bookings still unmarked; each picked once.
create function claim_attendance_nudges() returns json
language sql volatile security definer set search_path = public as $$
  with due as (
    update released_class c set nudged_at = now()
    where c.nudged_at is null and c.status = 'open'
      and c.starts_at + make_interval(mins => c.duration_min + 60) <= now()
      and c.starts_at > now() - interval '3 days'
      and exists (select 1 from booking b where b.class_id = c.id and b.status = 'booked')
    returning c.id)
  select coalesce(json_agg(id), '[]'::json) from due
$$;

create function class_nudge_payload(p_class uuid) returns json
language sql stable security definer set search_path = public as $$
  select json_build_object('class_id', c.id, 'class_type', c.class_type, 'starts_at', c.starts_at, 'studio', s.name,
    'notify_email', s.notify_email, 'owner_email', (select email from auth.users where id = s.owner_id),
    'to_mark', (select count(*) from booking b where b.class_id = c.id and b.status = 'booked'))
  from released_class c join studio s on s.id = c.studio_id where c.id = p_class
$$;

-- R21 (server only): the thank-you/feedback email goes once per booking, only to people who came.
create function claim_thanks(p_booking uuid) returns boolean
language sql volatile security definer set search_path = public as $$
  with t as (update booking set thanked_at = now() where id = p_booking and status = 'attended' and thanked_at is null returning id)
  select exists (select 1 from t)
$$;

-- R20: team pilot dashboard across studios (only emails listed in team_member).
create function is_team() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from team_member t join auth.users u on lower(u.email) = lower(t.email) where u.id = auth.uid())
$$;

create function pilot_metrics(p_from date, p_to date) returns json
language plpgsql stable security definer set search_path = public as $$
begin
  if not is_team() then return json_build_object('ok', false, 'code', 'not_team'); end if;
  return (
    with cls as (select c.*, s.name as studio_name, s.daba_fee_pct as pct from released_class c join studio s on s.id = c.studio_id
                 where c.starts_at >= p_from and c.starts_at < p_to + 1),
    per as (select c.id, c.studio_id, c.studio_name, c.price_mad, c.pct, c.seats_released as released,
              count(b.*) filter (where b.status <> 'cancelled') as booked,
              count(b.*) filter (where b.status = 'attended') as came,
              count(b.*) filter (where b.status = 'no_show') as no_show,
              count(b.*) filter (where b.status = 'cancelled' and b.cancelled_late) as late_cancel,
              count(b.*) filter (where b.feedback = 'yes') as fb_yes,
              count(b.*) filter (where b.feedback = 'no') as fb_no
            from cls c left join booking b on b.class_id = c.id
            group by c.id, c.studio_id, c.studio_name, c.price_mad, c.pct, c.seats_released),
    st as (select studio_id, studio_name as name, count(*) as classes, sum(released) as released, sum(booked) as booked,
              sum(came) as came, sum(no_show) as no_show, sum(late_cancel) as late_cancel, sum(fb_yes) as fb_yes, sum(fb_no) as fb_no,
              sum(round((came + no_show + late_cancel) * price_mad * pct / 100, 2)) as daba_fee_mad
           from per group by studio_id, studio_name),
    goers as (select c.studio_id, b.phone, count(*) as visits from booking b join released_class c on c.id = b.class_id
              where b.status = 'attended' and c.starts_at < p_to + 1 group by c.studio_id, b.phone),
    st2 as (select st.*,
              (select count(*) from goers g where g.studio_id = st.studio_id and g.visits >= 2) as came_back,
              (select count(*) from goers g where g.studio_id = st.studio_id) as goers,
              exists (select 1 from released_class r where r.studio_id = st.studio_id
                      and r.created_at >= (select min(created_at) from released_class f where f.studio_id = st.studio_id) + interval '7 days')
                as releasing_after_week1
            from st)
    select json_build_object('ok', true, 'from', p_from, 'to', p_to,
      'targets', json_build_object('extra_per_class', 2, 'came_back_pct', 30),
      'totals', json_build_object(
        'studios', count(*), 'classes', coalesce(sum(classes),0), 'released', coalesce(sum(released),0),
        'booked', coalesce(sum(booked),0), 'came', coalesce(sum(came),0), 'no_show', coalesce(sum(no_show),0),
        'late_cancel', coalesce(sum(late_cancel),0),
        'extra_per_class', case when sum(classes) > 0 then round(sum(came)::numeric / sum(classes), 2) else 0 end,
        'show_up_pct', case when sum(came + no_show) > 0 then round(100.0 * sum(came) / sum(came + no_show)) else null end,
        'goers', coalesce(sum(goers),0), 'came_back', coalesce(sum(came_back),0),
        'came_back_pct', case when sum(goers) > 0 then round(100.0 * sum(came_back) / sum(goers)) else null end,
        'studios_releasing_after_week1', count(*) filter (where releasing_after_week1),
        'feedback_yes', coalesce(sum(fb_yes),0), 'feedback_no', coalesce(sum(fb_no),0),
        'daba_fee_mad', coalesce(sum(daba_fee_mad),0)),
      'studios', coalesce(json_agg(json_build_object('name', name, 'classes', classes, 'released', released, 'booked', booked,
        'came', came, 'no_show', no_show, 'late_cancel', late_cancel,
        'extra_per_class', round(came::numeric / classes, 2),
        'show_up_pct', case when came + no_show > 0 then round(100.0 * came / (came + no_show)) end,
        'goers', goers, 'came_back', came_back, 'releasing_after_week1', releasing_after_week1,
        'feedback_yes', fb_yes, 'feedback_no', fb_no, 'daba_fee_mad', daba_fee_mad) order by name), '[]'::json))
    from st2);
end $$;

-- ---------- Bounded permissions ----------
revoke all on all tables in schema public from public;
revoke execute on all functions in schema public from public;
do $$ begin
  if exists (select 1 from pg_roles where rolname = 'anon') then
    revoke all on all tables in schema public from anon, authenticated;
    revoke execute on all functions in schema public from anon, authenticated;
    -- anyone (signed in or not)
    grant execute on function get_class(uuid), list_open_classes(text,int,text), book_seat(uuid,text,text,text,text),
      my_booking(uuid), cancel_booking(uuid), give_feedback(uuid,text,text), join_waitlist(uuid,text,text,text) to anon, authenticated;
    -- signed-in accounts only
    grant execute on function my_profile(), save_profile(text,text), my_bookings(), create_studio(text,text,text,text),
      my_studios(), owner_studio(uuid), owner_update_studio(uuid,text,text,text,double precision,double precision,text,boolean),
      owner_release(uuid,timestamptz,text,text,numeric,int,boolean,text,int,int), owner_import_classes(uuid,jsonb,boolean),
      owner_withdraw(uuid), owner_set_listed(uuid,boolean), owner_classes(uuid), owner_bookings(uuid),
      owner_mark(uuid,text), owner_summary(uuid,date), pilot_metrics(date,date) to authenticated;
  end if;
  if exists (select 1 from pg_roles where rolname = 'service_role') then
    grant execute on function notification_payload(uuid), log_notification(uuid,text,text,text,text,text),
      claim_waitlist(uuid), claim_attendance_nudges(), class_nudge_payload(uuid), claim_thanks(uuid) to service_role;
  end if;
end $$;
