-- R19: every 15 minutes, call the `notify` Edge Function with {"type":"tick"} so owners get the
-- "who came?" email about 1 hour after a class that still has unmarked bookings.
-- Run ONCE in the Supabase SQL editor, after deploying the `notify` Edge Function.
--
-- 1. Database → Extensions: turn on pg_cron and pg_net (or Integrations → Cron → Enable).
-- 2. Project Settings → Vault → Add new secret: name `daba_webhook_secret`, value = the same text as the
--    WEBHOOK_SECRET Edge Function secret. (So the secret is never in this file or in Git.)
-- 3. Run the statement below.
-- To stop it later:  select cron.unschedule('daba-tick');
select cron.schedule('daba-tick', '*/15 * * * *', $$
  select net.http_post(
    url     := 'https://xbatdsrcvqoutxnllxvf.supabase.co/functions/v1/notify',
    headers := jsonb_build_object('Content-Type', 'application/json',
                 'x-webhook-secret', (select decrypted_secret from vault.decrypted_secrets where name = 'daba_webhook_secret')),
    body    := '{"type":"tick"}'::jsonb)
$$);
