-- UGX-CORE S1-A · 05 · m_field skeleton (NO business logic yet)
CREATE TABLE IF NOT EXISTS m_field.field_evidence (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  payload jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by uuid REFERENCES auth.users(id)
);
GRANT USAGE ON SCHEMA m_field TO authenticated, service_role;
GRANT SELECT, INSERT ON m_field.field_evidence TO authenticated;
GRANT ALL ON m_field.field_evidence TO service_role;
ALTER TABLE m_field.field_evidence ENABLE ROW LEVEL SECURITY;
CREATE POLICY "owner read" ON m_field.field_evidence
  FOR SELECT TO authenticated USING (created_by = auth.uid() OR kernel.has_role(auth.uid(),'system_admin'));
CREATE POLICY "auth insert" ON m_field.field_evidence
  FOR INSERT TO authenticated WITH CHECK (created_by = auth.uid());
