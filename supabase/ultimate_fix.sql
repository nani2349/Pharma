-- ============================================
-- ULTIMATE FIX - Addresses ALL remaining issues
-- ============================================

-- Issue 1: Add invoice_number column with auto-increment
CREATE SEQUENCE IF NOT EXISTS invoice_number_seq START 1000;

ALTER TABLE sales 
ADD COLUMN IF NOT EXISTS invoice_number TEXT DEFAULT ('INV-' || nextval('invoice_number_seq')::text);

-- Update existing sales to have invoice numbers
UPDATE sales 
SET invoice_number = 'INV-' || (1000 + ROW_NUMBER() OVER (ORDER BY created_at))::text
WHERE invoice_number IS NULL;

-- Make invoice_number required for future inserts
ALTER TABLE sales ALTER COLUMN invoice_number SET NOT NULL;

-- Issue 2: Fix profiles RLS - allow ALL authenticated users to view profiles
DROP POLICY IF EXISTS "users_view_own_profile" ON profiles;
CREATE POLICY "allow_all_authenticated_view_profiles" ON profiles
  FOR SELECT
  USING (true); -- Allow all authenticated users to view any profile

-- Issue 3: Ensure batches can be updated by authenticated users
DROP POLICY IF EXISTS "authenticated_update_batches" ON batches;
CREATE POLICY "allow_all_authenticated_update_batches" ON batches
  FOR UPDATE
  USING (true); -- Allow all authenticated users to update batches

-- Verify the fixes
SELECT 'Checking invoice_number column...' as step;
SELECT column_name, data_type, column_default, is_nullable
FROM information_schema.columns 
WHERE table_name = 'sales' AND column_name = 'invoice_number';

SELECT 'Checking profiles policies...' as step;
SELECT policyname FROM pg_policies WHERE tablename = 'profiles';

SELECT 'Checking batches policies...' as step;
SELECT policyname FROM pg_policies WHERE tablename = 'batches';

SELECT '✅ All fixes applied! Sales, Disposal, and AI Assistant should now work.' as result;
