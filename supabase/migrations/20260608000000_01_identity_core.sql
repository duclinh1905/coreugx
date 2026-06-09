-- UGX-CORE S1-A · 01 · m_identity (users mirror, roles, sessions, HR)

-- profiles (mirror of auth.users)
CREATE TABLE IF NOT EXISTS m_identity.profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email text,
  full_name text,
  phone text,
  staff_id text UNIQUE,
  department_id uuid,
  position_id uuid,
  region kernel.region_code,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- user_roles (role NEVER on profiles)
CREATE TABLE IF NOT EXISTS m_identity.user_roles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  role kernel.app_role NOT NULL,
  region kernel.region_code,
  is_primary boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(user_id, role)
);

-- has_role (security definer, only place auth.uid() bridges to RBAC)
CREATE OR REPLACE FUNCTION kernel.has_role(_user_id uuid, _role kernel.app_role)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public, m_identity AS $$
  SELECT EXISTS(SELECT 1 FROM m_identity.user_roles WHERE user_id=_user_id AND role=_role)
$$;

-- HR placeholders (kept inside m_identity per ARB S1)
CREATE TABLE IF NOT EXISTS m_identity.department (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text UNIQUE NOT NULL,
  name_vi text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS m_identity.position (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text UNIQUE NOT NULL,
  title_vi text NOT NULL,
  department_id uuid REFERENCES m_identity.department(id),
  created_at timestamptz NOT NULL DEFAULT now()
);

-- sessions (audit only, NOT auth source of truth)
CREATE TABLE IF NOT EXISTS m_identity.user_sessions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  device_id text,
  ip inet,
  user_agent text,
  started_at timestamptz NOT NULL DEFAULT now(),
  ended_at timestamptz
);

-- GRANTS (Data API)
GRANT USAGE ON SCHEMA m_identity TO authenticated, service_role;
GRANT SELECT ON m_identity.profiles, m_identity.department, m_identity.position TO authenticated;
GRANT SELECT ON m_identity.user_roles TO authenticated;
GRANT ALL ON ALL TABLES IN SCHEMA m_identity TO service_role;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA m_identity TO service_role;

-- RLS
ALTER TABLE m_identity.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE m_identity.user_roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE m_identity.user_sessions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "self read profile" ON m_identity.profiles
  FOR SELECT TO authenticated USING (id = auth.uid() OR kernel.has_role(auth.uid(),'system_admin'));
CREATE POLICY "self read roles" ON m_identity.user_roles
  FOR SELECT TO authenticated USING (user_id = auth.uid() OR kernel.has_role(auth.uid(),'system_admin'));
CREATE POLICY "self read sessions" ON m_identity.user_sessions
  FOR SELECT TO authenticated USING (user_id = auth.uid());

-- ============================================================
-- S1-B Patch v0.1.1 · B2: RLS for department & position
-- ============================================================
ALTER TABLE m_identity.department ENABLE ROW LEVEL SECURITY;
ALTER TABLE m_identity.position   ENABLE ROW LEVEL SECURITY;

CREATE POLICY "department read auth" ON m_identity.department
  FOR SELECT TO authenticated USING (true);
CREATE POLICY "position read auth"   ON m_identity.position
  FOR SELECT TO authenticated USING (true);
