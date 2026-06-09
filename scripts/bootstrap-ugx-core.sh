#!/usr/bin/env bash
set -euo pipefail
: "${SUPABASE_ACCESS_TOKEN:?missing}"
: "${SUPABASE_PROJECT_REF:?missing}"
: "${SUPABASE_DB_PASSWORD:?missing}"

# SAFETY GUARD — refuse to run against production
if [[ "$SUPABASE_PROJECT_REF" == "agagwjvtixdqlrgpfpmb" ]]; then
  echo "REFUSED: target is production UGX. Abort." >&2; exit 1
fi

echo "[1/4] Link CLI to project $SUPABASE_PROJECT_REF"
supabase link --project-ref "$SUPABASE_PROJECT_REF" -p "$SUPABASE_DB_PASSWORD"

echo "[2/4] Push migrations (9 schemas)"
supabase db push

echo "[3/4] Deploy 22 edge functions"
for fn in supabase/functions/*/; do
  name=$(basename "$fn"); [[ "$name" == "_shared" ]] && continue
  supabase functions deploy "$name" --project-ref "$SUPABASE_PROJECT_REF"
done

echo "[4/4] Smoke-test health-check"
curl -fsS "https://${SUPABASE_PROJECT_REF}.supabase.co/functions/v1/health-check" | tee /tmp/health.json
echo "✅ Bootstrap complete."
