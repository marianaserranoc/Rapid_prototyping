-- DEMO DATA for the presentation map. Every studio is fictional and labelled "(démo)" on screen.
-- This is NOT user evidence and must never be reported as real studios or bookings.
-- Before running: replace DEMO-PIN with a 6–10 digit PIN you keep private. Remove with demo-unseed.sql before any real pilot.
with s as (
  insert into studio (name, address, city, lat, lng, owner_pin_hash) values
   ('Atelier Reformer (démo)', 'Rue Ibnou Mounir, Maârif',      'Casablanca', 33.5808, -7.6367, extensions.crypt('DEMO-PIN', extensions.gen_salt('bf'))),
   ('Souffle Yoga (démo)',     'Rue Jean Jaurès, Gauthier',      'Casablanca', 33.5899, -7.6262, extensions.crypt('DEMO-PIN', extensions.gen_salt('bf'))),
   ('Ring Anfa (démo)',        'Boulevard d''Anfa, Racine',      'Casablanca', 33.5872, -7.6431, extensions.crypt('DEMO-PIN', extensions.gen_salt('bf'))),
   ('Core Corniche (démo)',    'Boulevard de la Corniche, Aïn Diab','Casablanca', 33.5925, -7.6690, extensions.crypt('DEMO-PIN', extensions.gen_salt('bf'))),
   ('Hyrox Box CIL (démo)',    'Quartier CIL, Hay Hassani',      'Casablanca', 33.5671, -7.6589, extensions.crypt('DEMO-PIN', extensions.gen_salt('bf'))),
   ('Pilates Agdal (démo)',    'Avenue de France, Agdal',        'Rabat',      33.9978, -6.8520, extensions.crypt('DEMO-PIN', extensions.gen_salt('bf'))),
   ('Studio Hassan (démo)',    'Avenue Mohammed V, Hassan',      'Rabat',      34.0168, -6.8346, extensions.crypt('DEMO-PIN', extensions.gen_salt('bf')))
  returning id, name)
insert into released_class (studio_id, starts_at, class_type, category, duration_min, instructor, price_mad, seats_released, listed)
select s.id, (date_trunc('day', now() + interval '1 hour') + v.d * interval '1 day' + v.h * interval '1 hour') at time zone 'UTC' - interval '1 hour',
       v.type, v.cat, v.dur, v.coach, v.price, v.seats, true
from s join (values
  ('Atelier Reformer (démo)', 1, 11, 'Reformer Pilates', 'reformer', 50, 'Salma', 300, 2),
  ('Atelier Reformer (démo)', 3, 14, 'Reformer Pilates', 'reformer', 50, 'Salma', 300, 3),
  ('Souffle Yoga (démo)',     1, 10, 'Vinyasa Yoga',     'yoga',     60, 'Nora',  180, 4),
  ('Souffle Yoga (démo)',     2, 15, 'Yin Yoga',         'yoga',     75, 'Nora',  180, 3),
  ('Ring Anfa (démo)',        2, 12, 'Boxing',           'boxing',   45, 'Omar',  200, 3),
  ('Core Corniche (démo)',    1, 13, 'Mat Pilates',      'pilates',  50, 'Ines',  250, 2),
  ('Core Corniche (démo)',    4, 11, 'Barre',            'barre',    45, 'Ines',  250, 4),
  ('Hyrox Box CIL (démo)',    2, 11, 'Hyrox training',   'hyrox',    60, 'Karim', 220, 5),
  ('Pilates Agdal (démo)',    1, 11, 'Reformer Pilates', 'reformer', 50, 'Lina',  280, 2),
  ('Studio Hassan (démo)',    3, 15, 'Vinyasa Yoga',     'yoga',     60, 'Sara',  170, 3)
) as v(name, d, h, type, cat, dur, coach, price, seats) on v.name = s.name;
