-- Removes every demo studio (and its classes and bookings) created by demo-seed.sql.
delete from studio where name like '%(démo)';
