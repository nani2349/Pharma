-- Add missing columns to medicines table for import compatibility
ALTER TABLE medicines 
ADD COLUMN IF NOT EXISTS hsn_code TEXT,
ADD COLUMN IF NOT EXISTS manufacturer TEXT,
ADD COLUMN IF NOT EXISTS notes TEXT;

-- Update RLS policy for categories to allow INSERT for authenticated users
-- This allows auto-creation of categories during import
DROP POLICY IF EXISTS "Admins can manage categories" ON categories;

CREATE POLICY "Admins can manage categories" ON categories
  FOR ALL TO authenticated USING (
    EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin')
  );

CREATE POLICY "Authenticated users can insert categories" ON categories
  FOR INSERT TO authenticated WITH CHECK (true);

-- Grant necessary permissions
GRANT ALL ON categories TO authenticated;
