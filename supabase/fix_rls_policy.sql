-- Fix RLS Policy for Profiles Table
-- Run this in Supabase SQL Editor to allow the handle_new_user() trigger to work

-- Add INSERT policy for profiles table
CREATE POLICY "System can insert profiles" ON profiles
  FOR INSERT WITH CHECK (true);
