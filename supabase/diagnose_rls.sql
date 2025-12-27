-- ============================================
-- DIAGNOSTIC: Check Current RLS Policies
-- ============================================
-- Run this first to see what policies exist on the profiles table

SELECT 
    schemaname,
    tablename,
    policyname,
    permissive,
    roles,
    cmd,
    qual,
    with_check
FROM pg_policies
WHERE tablename = 'profiles'
ORDER BY policyname;

-- ============================================
-- Expected Output:
-- ============================================
-- You should see these policies:
-- 1. "Profiles are viewable by authenticated users" - FOR SELECT
-- 2. "Users can update own profile" - FOR UPDATE
-- 3. "System can insert profiles" - FOR INSERT (THIS ONE IS MISSING IF ERROR PERSISTS)

-- ============================================
-- FIX: Add Missing INSERT Policy
-- ============================================
-- If "System can insert profiles" is missing, run this:

CREATE POLICY "System can insert profiles" ON profiles
  FOR INSERT WITH CHECK (true);

-- ============================================
-- ALTERNATIVE FIX: Disable RLS Temporarily
-- ============================================
-- If you want to test without RLS (NOT RECOMMENDED FOR PRODUCTION):
-- ALTER TABLE profiles DISABLE ROW LEVEL SECURITY;

-- ============================================
-- VERIFY TRIGGER EXISTS
-- ============================================
-- Check if the handle_new_user trigger is active:

SELECT 
    trigger_name,
    event_manipulation,
    event_object_table,
    action_statement,
    action_timing
FROM information_schema.triggers
WHERE trigger_name = 'on_auth_user_created';

-- ============================================
-- VERIFY FUNCTION EXISTS
-- ============================================
-- Check if the handle_new_user function exists:

SELECT 
    routine_name,
    routine_type,
    data_type
FROM information_schema.routines
WHERE routine_name = 'handle_new_user';
