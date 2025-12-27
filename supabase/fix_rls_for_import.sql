-- Fix RLS policies to allow medicine and batch insertion during import
-- Also add missing dosage form enum values

-- Add missing dosage forms to the enum
ALTER TYPE dosage_form ADD VALUE IF NOT EXISTS 'gel';
ALTER TYPE dosage_form ADD VALUE IF NOT EXISTS 'pack';
ALTER TYPE dosage_form ADD VALUE IF NOT EXISTS 'lotion';

-- Update RLS policy for medicines to allow INSERT for authenticated users
DROP POLICY IF EXISTS "Admins and pharmacists can manage medicines" ON medicines;

CREATE POLICY "Admins and pharmacists can manage medicines" ON medicines
  FOR ALL TO authenticated USING (
    EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role IN ('admin', 'pharmacist'))
  );

CREATE POLICY "Authenticated users can insert medicines" ON medicines
  FOR INSERT TO authenticated WITH CHECK (true);

-- Update RLS policy for batches to allow INSERT for authenticated users
DROP POLICY IF EXISTS "Admins and pharmacists can manage batches" ON batches;

CREATE POLICY "Admins and pharmacists can manage batches" ON batches
  FOR ALL TO authenticated USING (
    EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role IN ('admin', 'pharmacist'))
  );

CREATE POLICY "Authenticated users can insert batches" ON batches
  FOR INSERT TO authenticated WITH CHECK (true);

-- Grant necessary permissions
GRANT ALL ON medicines TO authenticated;
GRANT ALL ON batches TO authenticated;
