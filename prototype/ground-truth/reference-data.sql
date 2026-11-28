-- Fixed reference data for the ground-truth set. TEST DATA ONLY: fake studios, fake numbers.
-- Loaded fresh before every case by tests/run-ground-truth.mjs. Never load into the pilot database.
truncate notification_log, profile, booking, released_class, studio, app_setting cascade;
delete from auth.users where email like '%@test.daba';

-- Test accounts (fake). Owners of studio X, Y, Z; one goer; one account with no studio.
insert into auth.users (id, email) values
 ('0000000a-0000-0000-0000-00000000000a', 'owner.x@test.daba'),
 ('0000000b-0000-0000-0000-00000000000b', 'owner.y@test.daba'),
 ('0000000c-0000-0000-0000-00000000000c', 'owner.z@test.daba'),
 ('0000000d-0000-0000-0000-00000000000d', 'goer@test.daba'),
 ('0000000e-0000-0000-0000-00000000000e', 'newowner@test.daba');

insert into app_setting values ('owner_invite', extensions.crypt('DABA-TEST-INVITE', extensions.gen_salt('bf')));

insert into studio (id, name, address, city, lat, lng, owner_id) values
 ('11111111-1111-1111-1111-111111111111', 'Studio Atlas (test)', '1 Rue Test, Maarif, Casablanca', 'Casablanca', 33.5797, -7.6347, '0000000a-0000-0000-0000-00000000000a'),
 ('22222222-2222-2222-2222-222222222222', 'Box Rabat (test)',    '2 Avenue Test, Agdal, Rabat',    'Rabat',      33.9989, -6.8498, '0000000b-0000-0000-0000-00000000000b'),
 ('33333333-3333-3333-3333-333333333333', 'No Pin Yet (test)',   '3 Rue Test, Gauthier, Casablanca', 'Casablanca', null, null,   '0000000c-0000-0000-0000-00000000000c');

insert into released_class (id, studio_id, starts_at, class_type, category, instructor, price_mad, seats_released, listed) values
 ('aaaaaaaa-0000-0000-0000-000000000001', '11111111-1111-1111-1111-111111111111', now() + interval '2 days', 'Reformer', 'reformer', 'Salma', 300, 3, true),   -- C_OPEN
 ('aaaaaaaa-0000-0000-0000-000000000002', '11111111-1111-1111-1111-111111111111', now() + interval '3 days', 'Reformer', 'reformer', 'Salma', 300, 1, false),  -- C_LAST (hidden from map)
 ('aaaaaaaa-0000-0000-0000-000000000003', '22222222-2222-2222-2222-222222222222', now() + interval '2 days', 'Boxing',   'boxing',   'Omar',  250, 5, true),   -- C_Y (Rabat)
 ('aaaaaaaa-0000-0000-0000-000000000004', '11111111-1111-1111-1111-111111111111', now() + interval '4 days', 'Mat Pilates', 'pilates', 'Ines', 280, 3, true), -- C_PARTIAL
 ('aaaaaaaa-0000-0000-0000-000000000005', '11111111-1111-1111-1111-111111111111', '2026-11-17 11:00+01', 'Reformer', 'reformer', 'Salma', 300, 3, true),     -- W1 (past)
 ('aaaaaaaa-0000-0000-0000-000000000006', '11111111-1111-1111-1111-111111111111', '2026-11-19 11:00+01', 'Reformer', 'reformer', 'Salma', 300, 3, true),     -- W2 (past)
 ('aaaaaaaa-0000-0000-0000-000000000007', '11111111-1111-1111-1111-111111111111', now() + interval '20 days', 'Reformer', 'reformer', 'Salma', 300, 2, true), -- C_FAR
 ('aaaaaaaa-0000-0000-0000-000000000008', '33333333-3333-3333-3333-333333333333', now() + interval '1 day', 'Yoga', 'yoga', 'Nora', 200, 2, true);            -- C_NOPIN (no location)

insert into booking (id, class_id, first_name, phone, payment, status) values
 ('bbbbbbbb-0000-0000-0000-000000000000', 'aaaaaaaa-0000-0000-0000-000000000004', 'Nadia', '212611111111', 'studio', 'booked'),
 ('bbbbbbbb-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000005', 'Amal',  '212620000001', 'studio', 'attended'),
 ('bbbbbbbb-0000-0000-0000-000000000002', 'aaaaaaaa-0000-0000-0000-000000000005', 'Hiba',  '212620000002', 'card_demo', 'attended'),
 ('bbbbbbbb-0000-0000-0000-000000000003', 'aaaaaaaa-0000-0000-0000-000000000005', 'Sara',  '212620000003', 'studio', 'cancelled'),
 ('bbbbbbbb-0000-0000-0000-000000000004', 'aaaaaaaa-0000-0000-0000-000000000006', 'Yasmine','212620000004', 'studio', 'attended'),
 ('bbbbbbbb-0000-0000-0000-000000000005', 'aaaaaaaa-0000-0000-0000-000000000006', 'Rim',   '212620000005', 'studio', 'no_show');
