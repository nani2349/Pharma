-- ============================================
-- DISABLE BROKEN TRIGGER (Run this in Supabase SQL Editor)
-- ============================================

-- This will disable the trigger that's causing the signup to fail
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

-- Also drop the function since we're not using it
DROP FUNCTION IF EXISTS handle_new_user();

-- ============================================
-- VERIFICATION
-- ============================================

-- Check that the trigger is gone
SELECT trigger_name FROM information_schema.triggers 
WHERE trigger_name = 'on_auth_user_created';

-- Should return 0 rows

-- ============================================
-- IMPORTANT: After running this, your app will handle
-- profile creation manually in the registration code.
-- ============================================
