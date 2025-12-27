-- ============================================
-- COMPLETE FIX FOR SIGNUP ISSUE
-- Run this entire script in Supabase SQL Editor
-- ============================================

-- Step 1: Drop existing policies (to avoid conflicts)
DROP POLICY IF EXISTS "Profiles are viewable by authenticated users" ON profiles;
DROP POLICY IF EXISTS "Users can update own profile" ON profiles;
DROP POLICY IF EXISTS "System can insert profiles" ON profiles;

-- Step 2: Recreate all policies correctly
CREATE POLICY "Profiles are viewable by authenticated users" 
  ON profiles FOR SELECT 
  TO authenticated 
  USING (true);

CREATE POLICY "Users can update own profile" 
  ON profiles FOR UPDATE 
  TO authenticated 
  USING (auth.uid() = id);

CREATE POLICY "System can insert profiles" 
  ON profiles FOR INSERT 
  WITH CHECK (true);

-- Step 3: Verify the trigger function exists
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, email, name, role)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'name', split_part(NEW.email, '@', 1)),
    COALESCE((NEW.raw_user_meta_data->>'role')::user_role, 'staff')
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Step 4: Recreate the trigger
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION handle_new_user();

-- ============================================
-- VERIFICATION
-- ============================================

-- Check policies
SELECT policyname, cmd FROM pg_policies WHERE tablename = 'profiles';

-- Check trigger
SELECT trigger_name FROM information_schema.triggers WHERE trigger_name = 'on_auth_user_created';

-- You should see:
-- Policies: 3 rows (SELECT, UPDATE, INSERT)
-- Trigger: 1 row (on_auth_user_created)
