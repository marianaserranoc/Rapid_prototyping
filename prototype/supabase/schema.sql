-- Daba prototype: database schema, version 2 (28 Nov 2026)
-- Specs: specs/2026-11-27-*/ and specs/2026-11-28-*/  ·  Rules: AGENTS.md
--
-- Security model: Row Level Security is ON for every table with NO policies, so the public
-- (anon) key cannot read or write any table directly. Pages can only call the functions below.
-- Owner functions need the studio PIN (stored as a bcrypt hash). Owner sign-up needs an invite code.
-- Run: paste into the Supabase SQL editor. Undo: prototype/supabase/undo.sql.
--
-- v2 changes (team decisions, 28 Nov): the newcomers-only rule and member list were removed (anyone can
-- book); classes have a category and duration; a demo payment choice is recorded (no card data is ever
-- sent or stored); owners can sign up, edit their studio and import classes from Excel.

create schema if not exists extensions;
create extension if not exists pgcrypto with schema extensions;

-- ---------- Tables ----------
create table if not exists app_setting (               -- e.g. the owner invite code (hashed)
  key        text primary key,
  value_hash text not null
);

create table if not exists studio (
  id                uuid primary key default gen_random_uuid(),
  name              text not null check (length(name) between 2 and 80),
  address           text not null check (length(address) between 3 and 160),
  city              text not null default 'Casablanca' check (city in ('Casablanca','Rabat')),
  lat               double precision check (lat between 27 and 36),     -- Morocco
  lng               double precision check (lng between -14 and -1),
  cancellation_rule text not null default 'Free cancellation up to 3 hours before class.' check (length(cancellation_rule) <= 200),
  owner_pin_hash    text not null,
  created_at        timestamptz not null default now()
);

create table if not exists released_class (            -- R1
  id             uuid primary key default gen_random_uuid(),
  studio_id      uuid not null references studio(id) on delete cascade,
  starts_at      timestamptz not null,
  duration_min   int not null default 50 check (duration_min between 15 and 240),
  category       text not null default 'other'
                 check (category in ('reformer','pilates','yoga','barre','boxing','hyrox','dance','other')),
  class_type     text not null check (length(class_type) between 2 and 60),
  instructor     text not null check (length(instructor) between 1 and 60),
  price_mad      numeric(8,2) not null check (price_mad > 0 and price_mad <= 5000),  -- owner's figure, never changed by code
  seats_released int not null check (seats_released between 0 and 50),
  status         text not null default 'open' check (status in ('open','withdrawn')),
  listed         boolean not null default true   -- R9: owner can take a class off the public map
);

create table if not exists booking (                   -- R3–R8
  id           uuid primary key default gen_random_uuid(),
  class_id     uuid not null references released_class(id) on delete cascade,
  first_name   text not null,
  phone        text not null,
  payment      text not null default 'studio' check (payment in ('studio','card_demo')),  -- R10
  status       text not null default 'booked' check (status in ('booked','cancelled','attended','no_show')),
  booked_at    timestamptz not null default now(),
  cancel_token uuid not null default gen_random_uuid()
);
create unique index if not exists one_active_booking_per_phone
  on booking (class_id, phone) where status <> 'cancelled';           -- GT-B07

alter table app_setting    enable row level security;
alter table studio         enable row level security;
alter table released_class enable row level security;
alter table booking        enable row level security;
-- No policies on purpose: direct table access is denied to anon/authenticated.

-- ---------- Helpers (not callable by the public) ----------
create or replace function normalize_phone(p text) returns text
language plpgsql immutable as $$
declare d text;
begin
  if p is null then return null; end if;
  d := regexp_replace(p, '[^0-9]', '', 'g');
  if d like '00%' then d := substr(d, 3); end if;
  if length(d) = 10 and d like '0%' then d := '212' || substr(d, 2); end if;  -- 06… → 2126…
  if length(d) < 9 or length(d) > 15 then return null; end if;
  return d;
end $$;

create or replace function seats_taken(p_class uuid) returns int
language sql stable as $$
  select count(*)::int from booking where class_id = p_class and status <> 'cancelled'
$$;

create or replace function owner_ok(p_studio uuid, p_pin text) returns boolean
language sql stable security definer set search_path = public, extensions as $$
  select exists (select 1 from studio where id = p_studio and owner_pin_hash = crypt(p_pin, owner_pin_hash))
$$;

create or replace function class_json(c released_class, s studio) returns json
language sql stable set search_path = public as $$
  select json_build_object(
    'id', c.id, 'starts_at', c.starts_at, 'duration_min', c.duration_min, 'category', c.category,
    'class_type', c.class_type, 'instructor', c.instructor, 'price_mad', c.price_mad,
    'seats_left', greatest(c.seats_released - seats_taken(c.id), 0), 'seats_released', c.seats_released,
    'studio_id', s.id, 'studio', s.name, 'address', s.address, 'city', s.city, 'lat', s.lat, 'lng', s.lng,
    'cancellation_rule', s.cancellation_rule)
$$;

-- ---------- Public functions (classes app) ----------
-- One class: no personal data (GT-B08).
create or replace function get_class(p_class uuid) returns json
language sql stable security definer set search_path = public as $$
  select (class_json(c, s)::jsonb || jsonb_build_object('status',
            case when c.status = 'withdrawn' then 'withdrawn'
                 when c.starts_at <= now() then 'past'
                 when seats_taken(c.id) >= c.seats_released then 'full'
                 else 'open' end))::json
  from released_class c join studio s on s.id = c.studio_id where c.id = p_class
$$;

-- R9: open classes for the Explore list and map.
create or replace function list_open_classes(p_city text default null, p_days int default 7, p_category text default null) returns json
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

-- R3, R4, R5, R6, R10: book one class; atomic seat check; payment choice recorded (no card data).
create or replace function book_seat(p_class uuid, p_first_name text, p_phone text, p_payment text default 'studio') returns json
language plpgsql volatile security definer set search_path = public as $$
declare ph text := normalize_phone(p_phone); c released_class; s studio; b booking;
begin
  if coalesce(trim(p_first_name), '') = '' or length(trim(p_first_name)) > 40 then
    return json_build_object('ok', false, 'code', 'missing_name'); end if;
  if ph is null then return json_build_object('ok', false, 'code', 'invalid_phone'); end if;
  if coalesce(p_payment, 'studio') not in ('studio','card_demo') then
    return json_build_object('ok', false, 'code', 'bad_payment'); end if;
  -- Lock the class row: concurrent bookings for the same class queue here (R5, GT-B03).
  select * into c from released_class where id = p_class for update;
  if not found then return json_build_object('ok', false, 'code', 'not_found'); end if;
  if c.status <> 'open' then return json_build_object('ok', false, 'code', 'withdrawn'); end if;
  if c.starts_at <= now() then return json_build_object('ok', false, 'code', 'past'); end if;
  if exists (select 1 from booking where class_id = c.id and phone = ph and status <> 'cancelled') then
    return json_build_object('ok', false, 'code', 'already_booked');
  end if;
  if seats_taken(c.id) >= c.seats_released then return json_build_object('ok', false, 'code', 'full'); end if;

  insert into booking (class_id, first_name, phone, payment)
  values (c.id, trim(p_first_name), ph, coalesce(p_payment, 'studio')) returning * into b;
  select * into s from studio where id = c.studio_id;
  return json_build_object('ok', true, 'code', 'booked', 'booking_id', b.id, 'cancel_token', b.cancel_token,
    'confirmation', (class_json(c, s)::jsonb || jsonb_build_object('first_name', b.first_name, 'payment', b.payment))::json);
end $$;

-- My bookings: status of one booking, by its private token.
create or replace function my_booking(p_token uuid) returns json
language sql stable security definer set search_path = public as $$
  select (class_json(c, s)::jsonb || jsonb_build_object('status', b.status, 'payment', b.payment,
          'first_name', b.first_name))::json
  from booking b join released_class c on c.id = b.class_id join studio s on s.id = c.studio_id
  where b.cancel_token = p_token
$$;

-- R6: cancel from the ticket; seat reopens.
create or replace function cancel_booking(p_token uuid) returns json
language plpgsql volatile security definer set search_path = public as $$
declare n int;
begin
  update booking set status = 'cancelled' where cancel_token = p_token and status = 'booked';
  get diagnostics n = row_count;
  return json_build_object('ok', n = 1, 'code', case when n = 1 then 'cancelled' else 'not_found' end);
end $$;

-- ---------- Owner functions ----------
-- R11: sign up a studio with the invite code the team gives to pilot owners.
create or replace function owner_signup(p_invite text, p_name text, p_address text, p_city text, p_pin text) returns json
language plpgsql volatile security definer set search_path = public, extensions as $$
declare sid uuid;
begin
  if not exists (select 1 from app_setting where key = 'owner_invite' and value_hash = crypt(coalesce(p_invite,''), value_hash)) then
    return json_build_object('ok', false, 'code', 'bad_invite'); end if;
  if coalesce(p_pin, '') !~ '^[0-9]{6,10}$' then return json_build_object('ok', false, 'code', 'weak_pin'); end if;
  if length(trim(coalesce(p_name,''))) < 2 then return json_build_object('ok', false, 'code', 'missing_name'); end if;
  if length(trim(coalesce(p_address,''))) < 3 then return json_build_object('ok', false, 'code', 'missing_address'); end if;
  if p_city not in ('Casablanca','Rabat') then return json_build_object('ok', false, 'code', 'bad_city'); end if;
  insert into studio (name, address, city, owner_pin_hash)
  values (trim(p_name), trim(p_address), p_city, crypt(p_pin, gen_salt('bf'))) returning id into sid;
  return json_build_object('ok', true, 'code', 'created', 'studio_id', sid);
end $$;

create or replace function owner_studio(p_studio uuid, p_pin text) returns json
language plpgsql stable security definer set search_path = public as $$
declare s studio;
begin
  if not owner_ok(p_studio, p_pin) then return json_build_object('ok', false, 'code', 'bad_pin'); end if;
  select * into s from studio where id = p_studio;
  return json_build_object('ok', true, 'studio', json_build_object('id', s.id, 'name', s.name, 'address', s.address,
    'city', s.city, 'lat', s.lat, 'lng', s.lng, 'cancellation_rule', s.cancellation_rule));
end $$;

-- R12: owner edits studio profile, including the map location.
create or replace function owner_update_studio(p_studio uuid, p_pin text, p_name text, p_address text, p_city text,
  p_lat double precision, p_lng double precision, p_cancellation_rule text) returns json
language plpgsql volatile security definer set search_path = public as $$
begin
  if not owner_ok(p_studio, p_pin) then return json_build_object('ok', false, 'code', 'bad_pin'); end if;
  if p_city not in ('Casablanca','Rabat') then return json_build_object('ok', false, 'code', 'bad_city'); end if;
  if p_lat is not null and (p_lat not between 27 and 36 or p_lng not between -14 and -1) then
    return json_build_object('ok', false, 'code', 'bad_location'); end if;
  if length(trim(coalesce(p_name,''))) < 2 or length(trim(coalesce(p_address,''))) < 3 then
    return json_build_object('ok', false, 'code', 'missing_name'); end if;
  update studio set name = trim(p_name), address = trim(p_address), city = p_city, lat = p_lat, lng = p_lng,
    cancellation_rule = coalesce(nullif(trim(p_cancellation_rule), ''), cancellation_rule)
  where id = p_studio;
  return json_build_object('ok', true, 'code', 'saved');
end $$;

create or replace function owner_release(p_studio uuid, p_pin text, p_starts_at timestamptz,
  p_class_type text, p_instructor text, p_price_mad numeric, p_seats int, p_listed boolean default true,
  p_category text default 'other', p_duration_min int default 50) returns json
language plpgsql volatile security definer set search_path = public as $$
declare cid uuid;
begin
  if not owner_ok(p_studio, p_pin) then return json_build_object('ok', false, 'code', 'bad_pin'); end if;
  if p_price_mad is null or p_price_mad <= 0 or p_price_mad > 5000 then return json_build_object('ok', false, 'code', 'invalid_price'); end if;
  if p_seats is null or p_seats < 1 or p_seats > 50 then return json_build_object('ok', false, 'code', 'invalid_seats'); end if;
  if p_starts_at is null or p_starts_at <= now() then return json_build_object('ok', false, 'code', 'past'); end if;
  if coalesce(p_category,'other') not in ('reformer','pilates','yoga','barre','boxing','hyrox','dance','other') then
    return json_build_object('ok', false, 'code', 'bad_category'); end if;
  if coalesce(p_duration_min, 50) not between 15 and 240 then return json_build_object('ok', false, 'code', 'bad_duration'); end if;
  if length(trim(coalesce(p_class_type,''))) < 2 or length(trim(coalesce(p_instructor,''))) < 1 then
    return json_build_object('ok', false, 'code', 'missing_name'); end if;
  insert into released_class (studio_id, starts_at, class_type, instructor, price_mad, seats_released, listed, category, duration_min)
  values (p_studio, p_starts_at, trim(p_class_type), trim(p_instructor), p_price_mad, p_seats, coalesce(p_listed, true),
          coalesce(p_category, 'other'), coalesce(p_duration_min, 50)) returning id into cid;
  return json_build_object('ok', true, 'code', 'released', 'class_id', cid);
end $$;

-- R13: import a schedule from Excel/CSV. Rows arrive as JSON (the page parses the file).
-- Every row is validated; with p_commit = true, all rows are saved only if none has an error.
create or replace function owner_import_classes(p_studio uuid, p_pin text, p_rows jsonb, p_commit boolean default false) returns json
language plpgsql volatile security definer set search_path = public as $$
declare r jsonb; i int := 0; errs jsonb := '[]'::jsonb; ok_rows jsonb := '[]'::jsonb;
        d date; tm time; ts timestamptz; price numeric; seats int; dur int; cat text; typ text; coach text; listed boolean;
        seen text[] := '{}'; k text; row_errs jsonb;
begin
  if not owner_ok(p_studio, p_pin) then return json_build_object('ok', false, 'code', 'bad_pin'); end if;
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

-- R1: withdraw unbooked seats; booked seats are kept (GT-A03).
create or replace function owner_withdraw(p_class uuid, p_pin text) returns json
language plpgsql volatile security definer set search_path = public as $$
declare c released_class; taken int;
begin
  select * into c from released_class where id = p_class for update;
  if not found or not owner_ok(c.studio_id, p_pin) then return json_build_object('ok', false, 'code', 'bad_pin'); end if;
  taken := seats_taken(c.id);
  update released_class set seats_released = taken, status = 'withdrawn' where id = c.id;
  return json_build_object('ok', true, 'code', 'withdrawn', 'seats_kept', taken, 'seats_withdrawn', c.seats_released - taken);
end $$;

-- R9: owner shows or hides one class on the public map.
create or replace function owner_set_listed(p_class uuid, p_pin text, p_listed boolean) returns json
language plpgsql volatile security definer set search_path = public as $$
declare c released_class;
begin
  select * into c from released_class where id = p_class;
  if not found or not owner_ok(c.studio_id, p_pin) then return json_build_object('ok', false, 'code', 'bad_pin'); end if;
  update released_class set listed = coalesce(p_listed, false) where id = c.id;
  return json_build_object('ok', true, 'code', case when p_listed then 'listed' else 'unlisted' end);
end $$;

create or replace function owner_classes(p_studio uuid, p_pin text) returns json
language plpgsql stable security definer set search_path = public as $$
begin
  if not owner_ok(p_studio, p_pin) then return json_build_object('ok', false, 'code', 'bad_pin'); end if;
  return json_build_object('ok', true, 'classes', coalesce((
    select json_agg(json_build_object('id', c.id, 'starts_at', c.starts_at, 'duration_min', c.duration_min,
      'category', c.category, 'class_type', c.class_type, 'instructor', c.instructor, 'price_mad', c.price_mad,
      'seats_released', c.seats_released, 'seats_taken', seats_taken(c.id), 'status', c.status, 'listed', c.listed)
      order by c.starts_at)
    from released_class c where c.studio_id = p_studio), '[]'::json));
end $$;

-- Owner sees first names, the last 3 digits and the payment choice only (data minimisation).
create or replace function owner_bookings(p_class uuid, p_pin text) returns json
language plpgsql stable security definer set search_path = public as $$
declare c released_class;
begin
  select * into c from released_class where id = p_class;
  if not found or not owner_ok(c.studio_id, p_pin) then return json_build_object('ok', false, 'code', 'bad_pin'); end if;
  return json_build_object('ok', true, 'bookings', coalesce((
    select json_agg(json_build_object('id', b.id, 'first_name', b.first_name, 'phone_end', right(b.phone, 3),
      'payment', b.payment, 'status', b.status) order by b.booked_at)
    from booking b where b.class_id = p_class and b.status <> 'cancelled'), '[]'::json));
end $$;

-- R7: mark attended / no-show (correctable).
create or replace function owner_mark(p_booking uuid, p_pin text, p_status text) returns json
language plpgsql volatile security definer set search_path = public as $$
declare sid uuid; cur text;
begin
  select c.studio_id, b.status into sid, cur from booking b join released_class c on c.id = b.class_id where b.id = p_booking;
  if sid is null or not owner_ok(sid, p_pin) then return json_build_object('ok', false, 'code', 'bad_pin'); end if;
  if p_status not in ('attended','no_show') then return json_build_object('ok', false, 'code', 'bad_status'); end if;
  if cur = 'cancelled' then return json_build_object('ok', false, 'code', 'cancelled'); end if;
  update booking set status = p_status where id = p_booking;
  return json_build_object('ok', true, 'code', p_status);
end $$;

-- R8: weekly report (Monday-start week containing p_day).
create or replace function owner_summary(p_studio uuid, p_pin text, p_day date) returns json
language plpgsql stable security definer set search_path = public as $$
declare wk date := date_trunc('week', p_day)::date;
begin
  if not owner_ok(p_studio, p_pin) then return json_build_object('ok', false, 'code', 'bad_pin'); end if;
  return (
    with cls as (select * from released_class
                 where studio_id = p_studio and starts_at >= wk and starts_at < wk + 7),
         per as (select c.id, c.starts_at, c.class_type, c.price_mad, c.seats_released as released,
                   count(b.*) filter (where b.status <> 'cancelled') as booked,
                   count(b.*) filter (where b.status = 'attended') as attended,
                   count(b.*) filter (where b.status = 'no_show') as no_show
                 from cls c left join booking b on b.class_id = c.id
                 group by c.id, c.starts_at, c.class_type, c.price_mad, c.seats_released)
    select json_build_object('ok', true, 'week_start', wk,
      'totals', json_build_object(
        'released', coalesce(sum(released),0), 'booked', coalesce(sum(booked),0),
        'attended', coalesce(sum(attended),0), 'no_show', coalesce(sum(no_show),0),
        'revenue_mad', coalesce(sum(attended * price_mad),0)),
      'classes', coalesce(json_agg(json_build_object('id', id, 'starts_at', starts_at, 'class_type', class_type,
        'released', released, 'booked', booked, 'attended', attended, 'no_show', no_show,
        'revenue_mad', attended * price_mad) order by starts_at), '[]'::json))
    from per);
end $$;

-- ---------- Bounded permissions ----------
revoke all on all tables in schema public from public;
revoke execute on all functions in schema public from public;
do $$ begin
  if exists (select 1 from pg_roles where rolname = 'anon') then
    revoke all on all tables in schema public from anon, authenticated;
    revoke execute on all functions in schema public from anon, authenticated;
    grant execute on function
      get_class(uuid), list_open_classes(text,int,text), book_seat(uuid,text,text,text), my_booking(uuid),
      cancel_booking(uuid), owner_signup(text,text,text,text,text), owner_studio(uuid,text),
      owner_update_studio(uuid,text,text,text,text,double precision,double precision,text),
      owner_release(uuid,text,timestamptz,text,text,numeric,int,boolean,text,int),
      owner_import_classes(uuid,text,jsonb,boolean), owner_withdraw(uuid,text), owner_set_listed(uuid,text,boolean),
      owner_classes(uuid,text), owner_bookings(uuid,text), owner_mark(uuid,text,text), owner_summary(uuid,text,date)
      to anon;
  end if;
end $$;
