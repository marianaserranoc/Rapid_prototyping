-- TEST ONLY: what Supabase's Database Webhook does, done with pg_notify so tests/dev-server.mjs can forward it.
-- On Supabase you create the real webhook in the dashboard instead (see prototype/README.md → Messages).
create or replace function test_booking_webhook() returns trigger language plpgsql as $$
begin
  perform pg_notify('booking_webhook', json_build_object('type', TG_OP, 'table', TG_TABLE_NAME, 'schema', 'public',
    'record', row_to_json(NEW), 'old_record', case when TG_OP = 'UPDATE' then row_to_json(OLD) end)::text);
  return NEW;
end $$;
drop trigger if exists test_booking_webhook on booking;
create trigger test_booking_webhook after insert or update on booking for each row execute function test_booking_webhook();
