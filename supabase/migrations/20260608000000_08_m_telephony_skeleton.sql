-- UGX-CORE S1-A · 08 · m_telephony skeleton (NO business logic yet)
CREATE TABLE IF NOT EXISTS m_telephony.call_record (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  payload jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by uuid REFERENCES auth.users(id)
);
GRANT USAGE ON SCHEMA m_telephony TO authenticated, service_role;
GRANT SELECT, INSERT ON m_telephony.call_record TO authenticated;
GRANT ALL ON m_telephony.call_record TO service_role;
ALTER TABLE m_telephony.call_record ENABLE ROW LEVEL SECURITY;
CREATE POLICY "owner read" ON m_telephony.call_record
  FOR SELECT TO authenticated USING (created_by = auth.uid() OR kernel.has_role(auth.uid(),'system_admin'));
CREATE POLICY "auth insert" ON m_telephony.call_record
  FOR INSERT TO authenticated WITH CHECK (created_by = auth.uid());
