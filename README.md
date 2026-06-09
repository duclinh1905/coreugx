# ugx-core

UGX Core Independence Program — CE2.0 Foundation (S1-A scaffold).

> Generated 2026-06-08 · Read-only blueprint · NOT linked to production.

## Quickstart (S1-B, runs against a NEW Supabase project)

```bash
export SUPABASE_ACCESS_TOKEN=...     # personal access token
export SUPABASE_PROJECT_REF=...      # new project ref (NOT production)
export SUPABASE_DB_PASSWORD=...
./scripts/bootstrap-ugx-core.sh
```

## Layout
- `supabase/migrations/` — 9 schemas + kernel/identity primitives
- `supabase/functions/`  — 22 edge function skeletons
- `src/modules/`         — 9 module folders (public/internal split)
- `.github/workflows/`   — CI guardrails (schema-lint, module-deps, rls-coverage)

## Hard constraints
- No shared JWT secret with Production
- No shared user pool
- `enable_signup = false`, `enable_anonymous_sign_ins = false`
