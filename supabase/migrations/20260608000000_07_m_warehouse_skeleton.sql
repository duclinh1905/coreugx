-- UGX-CORE S1-A · 07 · m_warehouse skeleton (NO business logic yet)
CREATE TABLE IF NOT EXISTS m_warehouse.stock_movement (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  payload jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by uuid REFERENCES auth.users(id)
);
GRANT USAGE ON SCHEMA m_warehouse TO authenticated, service_role;
GRANT SELECT, INSERT ON m_warehouse.stock_movement TO authenticated;
GRANT ALL ON m_warehouse.stock_movement TO service_role;
ALTER TABLE m_warehouse.stock_movement ENABLE ROW LEVEL SECURITY;
CREATE POLICY "owner read" ON m_warehouse.stock_movement
  FOR SELECT TO authenticated USING (created_by = auth.uid() OR kernel.has_role(auth.uid(),'system_admin'));
CREATE POLICY "auth insert" ON m_warehouse.stock_movement
  FOR INSERT TO authenticated WITH CHECK (created_by = auth.uid());
