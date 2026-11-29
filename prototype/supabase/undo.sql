-- Undo: removes everything schema.sql created, in any version (all Daba data is lost).
do $$ declare f record; begin
  for f in select p.oid::regprocedure as sig from pg_proc p join pg_namespace n on n.oid = p.pronamespace
           where n.nspname = 'public' and p.proname in ('normalize_phone','seats_taken','owner_ok','class_json','get_class',
             'list_open_classes','check_offer','book_seat','my_booking','cancel_booking','owner_signup','owner_studio',
             'owner_update_studio','owner_release','owner_import_classes','owner_withdraw','owner_set_listed','owner_member',
             'owner_classes','owner_bookings','owner_mark','owner_summary','is_first_visit')
  loop execute 'drop function if exists ' || f.sig || ' cascade'; end loop;
end $$;
drop table if exists booking, released_class, member, studio, app_setting cascade;
