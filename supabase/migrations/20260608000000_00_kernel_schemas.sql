-- UGX-CORE S1-A · 00 · Create 9 module schemas + kernel primitives
CREATE SCHEMA IF NOT EXISTS kernel;
CREATE SCHEMA IF NOT EXISTS m_identity;
CREATE SCHEMA IF NOT EXISTS m_trust;
CREATE SCHEMA IF NOT EXISTS m_order;
CREATE SCHEMA IF NOT EXISTS m_dispatch;
CREATE SCHEMA IF NOT EXISTS m_field;
CREATE SCHEMA IF NOT EXISTS m_finance;
CREATE SCHEMA IF NOT EXISTS m_warehouse;
CREATE SCHEMA IF NOT EXISTS m_telephony;

-- kernel.types (shared enums)
CREATE SCHEMA IF NOT EXISTS kernel;
DO $$ BEGIN
  CREATE TYPE kernel.app_role AS ENUM (
    'super_admin','system_admin','ops_admin','cs_admin','cs_manager',
    'manager','accountant','warehouse_admin','dispatcher',
    'technician','driver','installer',
    'board_chair','board_member','employee','brand_admin','finance_admin','hr_admin'
  );
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE kernel.region_code AS ENUM ('north','central','south');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- kernel.clock
CREATE OR REPLACE FUNCTION kernel.now_vn() RETURNS timestamptz
LANGUAGE sql STABLE AS $$ SELECT (now() AT TIME ZONE 'Asia/Ho_Chi_Minh')::timestamptz $$;

-- kernel.region
CREATE TABLE IF NOT EXISTS kernel.region (
  code kernel.region_code PRIMARY KEY,
  name_vi text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
INSERT INTO kernel.region(code,name_vi) VALUES
  ('north','Miền Bắc'),('central','Miền Trung'),('south','Miền Nam')
ON CONFLICT DO NOTHING;

-- kernel.feature_flag
CREATE TABLE IF NOT EXISTS kernel.feature_flag (
  key text PRIMARY KEY,
  enabled boolean NOT NULL DEFAULT false,
  rollout_pct int NOT NULL DEFAULT 0,
  description text,
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- kernel.audit_log (append-only)
CREATE TABLE IF NOT EXISTS kernel.audit_log (
  id bigserial PRIMARY KEY,
  actor_id uuid,
  action text NOT NULL,
  target_table text,
  target_id text,
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  ip inet,
  user_agent text,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS audit_log_created_idx ON kernel.audit_log(created_at DESC);

-- kernel.event_bus (outbox)
CREATE TABLE IF NOT EXISTS kernel.event_bus (
  id bigserial PRIMARY KEY,
  topic text NOT NULL,
  payload jsonb NOT NULL,
  consumed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS event_bus_pending_idx ON kernel.event_bus(consumed_at, id) WHERE consumed_at IS NULL;

-- Permissions for kernel (read-only to authenticated, full to service_role)
GRANT USAGE ON SCHEMA kernel TO authenticated, anon, service_role;
GRANT SELECT ON kernel.region, kernel.feature_flag TO authenticated, anon;
GRANT ALL ON ALL TABLES IN SCHEMA kernel TO service_role;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA kernel TO service_role;

-- ============================================================
-- S1-B Patch v0.1.1 · B1: RLS + minimal policies for kernel
-- ============================================================
ALTER TABLE kernel.region        ENABLE ROW LEVEL SECURITY;
ALTER TABLE kernel.feature_flag  ENABLE ROW LEVEL SECURITY;
ALTER TABLE kernel.audit_log     ENABLE ROW LEVEL SECURITY;
ALTER TABLE kernel.event_bus     ENABLE ROW LEVEL SECURITY;

-- region: master data, read for all authenticated + anon (public lookup)
CREATE POLICY "region read all"        ON kernel.region
  FOR SELECT TO authenticated, anon USING (true);

-- feature_flag: read for authenticated only (no anon leak of internal flags)
CREATE POLICY "feature_flag read auth" ON kernel.feature_flag
  FOR SELECT TO authenticated USING (true);

-- audit_log: append-only; only system_admin can read; writes via service_role
CREATE POLICY "audit_log admin read"   ON kernel.audit_log
  FOR SELECT TO authenticated USING (kernel.has_role(auth.uid(),'system_admin'));

-- event_bus: outbox — no client access at all; only service_role (GRANT ALL above)
-- Empty policy set with RLS enabled => denies all non-service_role access.
