#!/usr/bin/env bash
# Local test of the notify Edge Function. Needs: DATABASE_URL (local test DB), deno, node + pg.
set -e
cd "$(dirname "$0")/.."
psql "$DATABASE_URL" -q -f tests/mock-supabase-auth.sql -f supabase/schema.sql -f ground-truth/reference-data.sql 2>/dev/null
# three bookings: signed-in goer (email from account), guest without email at a studio with no owner, guest whose email fails
IDS=$(psql "$DATABASE_URL" -tA -v ON_ERROR_STOP=1 <<'SQL'
update studio set owner_id = null where id = '22222222-2222-2222-2222-222222222222';
begin; set local role authenticated; select set_config('request.jwt.claims','{"sub":"0000000d-0000-0000-0000-00000000000d"}',true);
create temp table t1 as select book_seat('aaaaaaaa-0000-0000-0000-000000000001','Leila','0655443322','card_demo') as r; commit;
create temp table t2 as select book_seat('aaaaaaaa-0000-0000-0000-000000000003','Hiba','0611000001') as r;
create temp table t3 as select book_seat('aaaaaaaa-0000-0000-0000-000000000004','Sara','0622000002','studio','fail@example.com') as r;
update released_class set starts_at = date_trunc('day', now()) + interval '2 days 10 hours' where id = 'aaaaaaaa-0000-0000-0000-000000000001';
-- R21/R22: someone the owner just marked as came (has an email)
insert into booking (id, class_id, first_name, phone, email, status) values
  ('bbbbbbbb-0000-0000-0000-0000000000a4','aaaaaaaa-0000-0000-0000-000000000005','Nour','212600000044','nour@test.daba','attended');
-- R24: full 1-seat class, its booking cancelled, one person waiting
insert into booking (id, class_id, first_name, phone, status, cancelled_at) values
  ('bbbbbbbb-0000-0000-0000-0000000000a5','aaaaaaaa-0000-0000-0000-000000000002','Kenza','212600000055','cancelled', now());
insert into waitlist (class_id, first_name, phone, email) values ('aaaaaaaa-0000-0000-0000-000000000002','Lina','212600000066','lina@test.daba');
-- R19: a class that ended about 2 h ago with one booking not marked yet
insert into released_class (id, studio_id, starts_at, duration_min, class_type, instructor, price_mad, seats_released)
  values ('aaaaaaaa-0000-0000-0000-0000000000e1','11111111-1111-1111-1111-111111111111', now() - interval '3 hours', 50, 'Evening Reformer', 'Salma', 300, 3);
insert into booking (class_id, first_name, phone) values ('aaaaaaaa-0000-0000-0000-0000000000e1','Rania','212600000088');
select json_build_object('b1',(select r->>'booking_id' from t1),'t1',(select r->>'cancel_token' from t1),
                         'b2',(select r->>'booking_id' from t2),'b3',(select r->>'booking_id' from t3));
SQL
)
IDS=$(echo "$IDS" | grep '"b1"' | tail -1)
node tests/notify-mocks.mjs & MOCK=$!; sleep 1
trap "kill $MOCK" EXIT
IDS="$IDS" SUPABASE_URL=http://localhost:8799 SUPABASE_SERVICE_ROLE_KEY=test-service-key WEBHOOK_SECRET=test-secret \
BREVO_API_KEY=test-brevo-key BREVO_URL=http://localhost:8799/brevo SENDER_EMAIL=daba@test.daba APP_URL=https://example.test/web \
WHATSAPP_TOKEN=test-wa-token WHATSAPP_PHONE_ID=123 WHATSAPP_API_BASE=http://localhost:8799/wa \
"${DENO:-deno}" run --allow-net --allow-env tests/notify_test.ts
echo; echo "Message log:"; psql "$DATABASE_URL" -tA -c "select event, audience, channel, status, coalesce(left(detail,40),'') from notification_log order by id"
