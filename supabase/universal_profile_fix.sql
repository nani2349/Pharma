-- =================================================================
-- UNIVERSAL FIX SCRIPT
-- Handles 'name' vs 'full_name' column differences automatically.
-- =================================================================

-- 1. ADAPTIVE PROFILE BACKFILL
DO $$
DECLARE
    has_name BOOLEAN;
    has_full_name BOOLEAN;
BEGIN
    SELECT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'profiles' AND column_name = 'name') INTO has_name;
    SELECT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'profiles' AND column_name = 'full_name') INTO has_full_name;

    -- Ensure email column exists (added in previous step, but just in case)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'profiles' AND column_name = 'email') THEN
        ALTER TABLE profiles ADD COLUMN email TEXT;
    END IF;

    IF has_name AND has_full_name THEN
        -- Both columns exist (populate both)
        INSERT INTO public.profiles (id, name, full_name, email, role)
        SELECT 
            id, 
            COALESCE(raw_user_meta_data->>'full_name', 'System User'), 
            COALESCE(raw_user_meta_data->>'full_name', 'System User'), 
            email, 
            'pharmacist'
        FROM auth.users
        WHERE id NOT IN (SELECT id FROM public.profiles);
        
    ELSIF has_name THEN
        -- Only 'name' exists
        INSERT INTO public.profiles (id, name, email, role)
        SELECT 
            id, 
            COALESCE(raw_user_meta_data->>'full_name', 'System User'), 
            email, 
            'pharmacist'
        FROM auth.users
        WHERE id NOT IN (SELECT id FROM public.profiles);
        
    ELSE
        -- Only 'full_name' exists (or neither? we added full_name before, so it should exist)
        -- If neither, we add full_name and insert
        IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'profiles' AND column_name = 'full_name') THEN
             ALTER TABLE profiles ADD COLUMN full_name TEXT;
        END IF;

        INSERT INTO public.profiles (id, full_name, email, role)
        SELECT 
            id, 
            COALESCE(raw_user_meta_data->>'full_name', 'System User'), 
            email, 
            'pharmacist'
        FROM auth.users
        WHERE id NOT IN (SELECT id FROM public.profiles);
    END IF;
END $$;

-- 2. ENSURE INVOICE NUMBER DEFAULT (Sales Error Fix)
CREATE SEQUENCE IF NOT EXISTS invoice_number_seq START 1000;
ALTER TABLE sales 
    ALTER COLUMN invoice_number SET DEFAULT ('INV-' || nextval('invoice_number_seq'::regclass)::text);

-- 3. ENSURE BATCH ENUMS (Disposal Fix)
DO $$
BEGIN
    ALTER TYPE batch_status ADD VALUE IF NOT EXISTS 'depleted';
    ALTER TYPE batch_status ADD VALUE IF NOT EXISTS 'disposed';
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- 4. ENSURE PERMISSIONS (RLS Fix)
-- Drop to clear
DROP POLICY IF EXISTS "allow_everything_profiles" ON profiles;
DROP POLICY IF EXISTS "allow_all_read_profiles" ON profiles;
DROP POLICY IF EXISTS "allow_user_update_profiles" ON profiles;
DROP POLICY IF EXISTS "allow_user_insert_profiles" ON profiles;

-- Create Permissive Policies
CREATE POLICY "allow_everything_profiles" ON profiles
    FOR ALL TO authenticated USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "allow_all_sales_access" ON sales;
CREATE POLICY "allow_all_sales_access" ON sales
    FOR ALL TO authenticated USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "allow_all_batches_access" ON batches;
CREATE POLICY "allow_all_batches_access" ON batches
    FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- 5. VERIFY
SELECT count(*) as profiles_count FROM profiles;
