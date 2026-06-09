// UGX-CORE · fsm-transition · skeleton (S1-A)
// Module: m_order — Authoritative FSM transitions
// TODO(S2): implement business logic; this is a deploy-only stub.
import { corsHeaders } from "../_shared/cors.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  return new Response(JSON.stringify({
    function: "fsm-transition", module: "m_order", status: "skeleton", version: "s1a"
  }), { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 200 });
});
