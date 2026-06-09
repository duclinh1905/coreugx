-- UGX-CORE S1-A · 03 · m_order skeleton (NO business logic yet)
CREATE TABLE IF NOT EXISTS m_order.service_order (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  payload jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by uuid REFERENCES auth.users(id)
);
GRANT USAGE ON SCHEMA m_order TO authenticated, service_role;
GRANT SELECT, INSERT ON m_order.service_order TO authenticated;
GRANT ALL ON m_order.service_order TO service_role;
ALTER TABLE m_order.service_order ENABLE ROW LEVEL SECURITY;
CREATE POLICY "owner read" ON m_order.service_order
  FOR SELECT TO authenticated USING (created_by = auth.uid() OR kernel.has_role(auth.uid(),'system_admin'));
CREATE POLICY "auth insert" ON m_order.service_order
  FOR INSERT TO authenticated WITH CHECK (created_by = auth.uid());
