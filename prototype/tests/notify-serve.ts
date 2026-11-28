// TEST ONLY: serves the real notify handler on :8798 for the browser run.
import { handle } from "../supabase/functions/notify/index.ts";
Deno.serve({ port: 8798, onListen: () => console.log("notify on :8798") }, handle);
