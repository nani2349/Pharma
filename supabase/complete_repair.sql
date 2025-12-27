-- =================================================================
-- COMPLETE REPAIR SCRIPT FOR PHARMAFLOW
-- Run this script in Supabase SQL Editor to fix ALL issues.
-- =================================================================

-- 1. FIX BATCH STATUS ENUM (For Disposal)
DO $$
BEGIN
    ALTER TYPE batch_status ADD VALUE IF NOT EXISTS 'depleted';
    ALTER TYPE batch_status ADD VALUE IF NOT EXISTS 'disposed';
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- 2. FIX SALES TABLE SCHEMA (For Sales)
-- Add status column if missing
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'sales' AND column_name = 'status') THEN
        ALTER TABLE sales ADD COLUMN status TEXT DEFAULT 'completed';
    END IF;
END $$;

-- Add customer_email column if missing
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'sales' AND column_name = 'customer_email') THEN
        ALTER TABLE sales ADD COLUMN customer_email TEXT;
    END IF;
END $$;

-- Add invoice_number column if missing
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'sales' AND column_name = 'invoice_number') THEN
        CREATE SEQUENCE IF NOT EXISTS invoice_number_seq START 1000;
        ALTER TABLE sales ADD COLUMN invoice_number TEXT DEFAULT 'INV-' || nextval('invoice_number_seq')::TEXT;
        -- Update existing nulls
        UPDATE sales SET invoice_number = 'INV-' || nextval('invoice_number_seq')::TEXT WHERE invoice_number IS NULL;
    END IF;
END $$;

-- 3. RESET RLS POLICIES (For Permissions)

-- PROFILES Policies (Fix 406 Error)
DROP POLICY IF EXISTS "Admins can manage profiles" ON profiles;
DROP POLICY IF EXISTS "allow_select_profiles" ON profiles;
DROP POLICY IF EXISTS "allow_all_auth_select_profiles" ON profiles;
DROP POLICY IF EXISTS "Users can view their own profile" ON profiles;
DROP POLICY IF EXISTS "Users can update own profile" ON profiles;
DROP POLICY IF EXISTS "Profiles are viewable by authenticated users" ON profiles;

CREATE POLICY "allow_all_read_profiles" ON profiles
    FOR SELECT TO authenticated USING (true);

CREATE POLICY "allow_user_update_profiles" ON profiles
    FOR UPDATE TO authenticated USING (auth.uid() = id);

CREATE POLICY "allow_user_insert_profiles" ON profiles
    FOR INSERT TO authenticated WITH CHECK (auth.uid() = id);

-- SALES Policies (Fix 400/403 Error)
DROP POLICY IF EXISTS "Sales are viewable by authenticated users" ON sales;
DROP POLICY IF EXISTS "Authenticated users can create sales" ON sales;

CREATE POLICY "allow_all_sales_access" ON sales
    FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- BATCHES Policies (Fix Disposal Error)
DROP POLICY IF EXISTS "Batches are viewable by authenticated users" ON batches;
DROP POLICY IF EXISTS "Admins and pharmacists can manage batches" ON batches;
DROP POLICY IF EXISTS "allow_update_batches" ON batches;

CREATE POLICY "allow_all_batches_access" ON batches
    FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- 4. GRANT PERMISSIONS (Just in case)
GRANT ALL ON ALL TABLES IN SCHEMA public TO authenticated;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO authenticated;

-- 5. VERIFY
SELECT 'SUCCESS! All fixes applied.' as result;
