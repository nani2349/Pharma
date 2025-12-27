-- Check and Fix Batch Status Enum
DO $$
BEGIN
    ALTER TYPE batch_status ADD VALUE IF NOT EXISTS 'depleted';
    ALTER TYPE batch_status ADD VALUE IF NOT EXISTS 'disposed';
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- Fix Batches RLS (Reset to simple permissive)
DROP POLICY IF EXISTS "Admins and pharmacists can manage batches" ON batches;
DROP POLICY IF EXISTS "allow_update_batches" ON batches;
DROP POLICY IF EXISTS "allow_all_authenticated_update_batches" ON batches;

CREATE POLICY "allow_all_authenticated_update_batches" ON batches
    FOR UPDATE
    TO authenticated
    USING (true);

CREATE POLICY "allow_all_authenticated_select_batches" ON batches
    FOR SELECT
    TO authenticated
    USING (true);

-- Fix Profiles RLS (Ensure no recursion)
DROP POLICY IF EXISTS "Admins can manage profiles" ON profiles;
DROP POLICY IF EXISTS "allow_select_profiles" ON profiles;

CREATE POLICY "allow_all_auth_select_profiles" ON profiles
    FOR SELECT
    TO authenticated
    USING (true);

-- Grant Permissions
GRANT ALL ON batches TO authenticated;
GRANT ALL ON profiles TO authenticated;

-- Test Query (Verify it works)
SELECT * FROM batches LIMIT 1;
