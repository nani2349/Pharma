-- =================================================================
-- FIX MISSING COLUMN & RELOAD CACHE
-- Fixes "Could not find usage_instructions" error.
-- =================================================================

-- 1. ADD MISSING COLUMN
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'sale_items' AND column_name = 'usage_instructions') THEN
        ALTER TABLE sale_items ADD COLUMN usage_instructions TEXT;
    END IF;
END $$;

-- 2. RELOAD SCHEMA CACHE (Vital for Supabase to see the change)
NOTIFY pgrst, 'reload schema';

-- 3. JUST IN CASE: Grant permissions again
GRANT ALL ON sale_items TO authenticated;

-- 4. VERIFY
SELECT count(*) as columns_count 
FROM information_schema.columns 
WHERE table_name = 'sale_items' AND column_name = 'usage_instructions';
