// UGX-CORE · field-evidence-upload · skeleton (S1-A)
// Module: m_field — Signed-URL evidence ingest
// TODO(S2): implement business logic; this is a deploy-only stub.
import { corsHeaders } from "../_shared/cors.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  return new Response(JSON.stringify({
    function: "field-evidence-upload", module: "m_field", status: "skeleton", version: "s1a"
  }), { headers: { ...corsHeaders, "Content-Type": "application/json" }, status: 200 });
});
