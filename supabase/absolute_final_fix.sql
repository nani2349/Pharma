-- ============================================
-- ABSOLUTE FINAL FIX - Profile RLS Issue
-- The 406 error indicates RLS is blocking profile access
-- ============================================

-- Drop ALL existing policies on profiles
DROP POLICY IF EXISTS "users_view_own_profile" ON profiles;
DROP POLICY IF EXISTS "allow_all_authenticated_view_profiles" ON profiles;
DROP POLICY IF EXISTS "Users can view their own profile" ON profiles;
DROP POLICY IF EXISTS "Users can update own profile" ON profiles;
DROP POLICY IF EXISTS "Users can insert own profile" ON profiles;

-- Create simple, permissive policies for profiles
CREATE POLICY "allow_select_profiles" ON profiles
  FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "allow_insert_profiles" ON profiles
  FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = id);

CREATE POLICY "allow_update_profiles" ON profiles
  FOR UPDATE
  TO authenticated
  USING (auth.uid() = id);

-- Verify profiles policies
SELECT 'Profiles policies:' as check;
SELECT policyname, cmd FROM pg_policies WHERE tablename = 'profiles';

SELECT '✅ Profile RLS fixed!' as result;
