#!/usr/bin/env bash
# Full local browser run: database (reference data + webhook stand-in), dev server, notify function, browser test.
set -e
cd "$(dirname "$0")/.."
psql "$DATABASE_URL" -q -f tests/mock-supabase-auth.sql -f supabase/schema.sql -f ground-truth/reference-data.sql -f tests/mock-webhook.sql 2>/dev/null
pkill -f tests/dev-server.mjs 2>/dev/null || true; pkill -f tests/notify-serve.ts 2>/dev/null || true; sleep 0.5
NOTIFY_URL=http://localhost:8798 node tests/dev-server.mjs > /tmp/daba-dev.log 2>&1 & DEV=$!
SUPABASE_URL=http://localhost:8787 SUPABASE_SERVICE_ROLE_KEY=test-service-key WEBHOOK_SECRET=test-secret \
BREVO_API_KEY=test-brevo-key BREVO_URL=http://localhost:8787/__mock/brevo SENDER_EMAIL=daba@test.daba APP_URL=http://localhost:8787 \
WHATSAPP_TOKEN=test WHATSAPP_PHONE_ID=123 WHATSAPP_API_BASE=http://localhost:8787/__mock/wa \
"${DENO:-deno}" run --allow-net --allow-env tests/notify-serve.ts > /tmp/daba-notify.log 2>&1 & FN=$!
trap "kill $DEV $FN 2>/dev/null" EXIT
sleep 2
python3 tests/e2e_demo.py "${1:-/tmp/daba-shots}"
echo; echo "Messages logged:"; psql "$DATABASE_URL" -tA -c "select event, audience, channel, status from notification_log order by id"
