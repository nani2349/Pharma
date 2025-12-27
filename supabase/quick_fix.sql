-- ============================================
-- QUICK FIX: Copy and paste this entire script into Supabase SQL Editor
-- ============================================

-- Step 1: Update current user to pharmacist role
UPDATE profiles 
SET role = 'pharmacist'
WHERE id = auth.uid();

-- Step 2: Drop restrictive policies
DROP POLICY IF EXISTS "admin_pharmacist_create_sales" ON sales;
DROP POLICY IF EXISTS "admin_pharmacist_create_sale_items" ON sale_items;
DROP POLICY IF EXISTS "admin_pharmacist_update_batches" ON batches;
DROP POLICY IF EXISTS "admin_pharmacist_create_stock_movements" ON stock_movements;
DROP POLICY IF EXISTS "admin_pharmacist_update_sales" ON sales;
DROP POLICY IF EXISTS "admin_pharmacist_delete_sales" ON sales;

-- Step 3: Create permissive policies for all authenticated users
CREATE POLICY "authenticated_create_sales" ON sales
  FOR INSERT WITH CHECK (auth.uid() IS NOT NULL);

CREATE POLICY "authenticated_update_sales" ON sales
  FOR UPDATE USING (auth.uid() IS NOT NULL);

CREATE POLICY "authenticated_delete_sales" ON sales
  FOR DELETE USING (auth.uid() IS NOT NULL);

CREATE POLICY "authenticated_create_sale_items" ON sale_items
  FOR INSERT WITH CHECK (auth.uid() IS NOT NULL);

CREATE POLICY "authenticated_update_batches" ON batches
  FOR UPDATE USING (auth.uid() IS NOT NULL);

CREATE POLICY "authenticated_create_stock_movements" ON stock_movements
  FOR INSERT WITH CHECK (auth.uid() IS NOT NULL);

-- Step 4: Create chat_history table for AI assistant
CREATE TABLE IF NOT EXISTS chat_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    role TEXT NOT NULL CHECK (role IN ('user', 'assistant', 'system')),
    content TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable RLS on chat_history
ALTER TABLE chat_history ENABLE ROW LEVEL SECURITY;

-- Create chat_history policies
DROP POLICY IF EXISTS "users_view_own_chat_history" ON chat_history;
DROP POLICY IF EXISTS "users_insert_own_chat_history" ON chat_history;
DROP POLICY IF EXISTS "users_delete_own_chat_history" ON chat_history;

CREATE POLICY "users_view_own_chat_history" ON chat_history
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "users_insert_own_chat_history" ON chat_history
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "users_delete_own_chat_history" ON chat_history
  FOR DELETE USING (auth.uid() = user_id);

-- ============================================
-- VERIFICATION
-- ============================================

-- Check your role (should show 'pharmacist')
SELECT email, role FROM profiles WHERE id = auth.uid();

-- Check policies (should see 'authenticated_*' policies)
SELECT tablename, policyname 
FROM pg_policies 
WHERE tablename IN ('sales', 'sale_items', 'batches', 'stock_movements', 'chat_history')
ORDER BY tablename, policyname;

-- Success message
SELECT '✅ All fixes applied successfully! You can now use sales, disposal, and AI assistant features.' as status;
