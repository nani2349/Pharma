# PharmaFlow Setup Guide

## Step 1: Run SQL Fix Script

1. Open your Supabase project dashboard
2. Navigate to **SQL Editor** (left sidebar)
3. Click **New Query**
4. Copy the contents of `supabase/fix_all_issues.sql`
5. Paste into the SQL editor
6. Click **Run** (or press Ctrl+Enter)

The script will:
- ✅ Update your user role to `pharmacist`
- ✅ Update RLS policies to allow authenticated users to create sales
- ✅ Allow authenticated users to update batches (for disposal)
- ✅ Create `chat_history` table for AI assistant

## Step 2: Configure Environment Variables

### Check if .env.local exists

Run this command to check:
```bash
ls -la .env.local
```

### If .env.local doesn't exist, create it:

Create a new file named `.env.local` in the project root with these contents:

```bash
# Supabase Configuration
NEXT_PUBLIC_SUPABASE_URL=your_supabase_project_url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_supabase_anon_key
SUPABASE_SERVICE_ROLE_KEY=your_supabase_service_role_key

# Groq AI Configuration (for AI Assistant)
GROQ_API_KEY=your_groq_api_key_here
```

### Get your Supabase credentials:

1. Go to [Supabase Dashboard](https://supabase.com/dashboard)
2. Select your project
3. Go to **Settings** → **API**
4. Copy:
   - **Project URL** → `NEXT_PUBLIC_SUPABASE_URL`
   - **anon/public key** → `NEXT_PUBLIC_SUPABASE_ANON_KEY`
   - **service_role key** → `SUPABASE_SERVICE_ROLE_KEY`

### Get your Groq API key:

1. Go to [Groq Console](https://console.groq.com/keys)
2. Sign up/Login (it's free!)
3. Click **Create API Key**
4. Copy the key → `GROQ_API_KEY`

### Restart the dev server:

After adding the keys, restart your development server:
```bash
# Press Ctrl+C to stop the current server
# Then run:
npm run dev
```

## Step 3: Verify Fixes

### Test Sales:
1. Navigate to `http://localhost:3000/dashboard/sales`
2. Search for a medicine and add it to cart
3. Click **Checkout**
4. Fill in customer details
5. Complete the sale
6. ✅ Should show success message with confetti

### Test Disposal:
1. Navigate to `http://localhost:3000/dashboard/management/expiring`
2. Find an expired or expiring batch
3. Click the **Dispose** button
4. Confirm the action
5. ✅ Batch should be marked as disposed (quantity = 0)

### Test AI Assistant:
1. Navigate to `http://localhost:3000/dashboard/assistant`
2. Type a message like: "What's running low in stock?"
3. Press Send
4. ✅ AI should respond with actual inventory data

## Troubleshooting

### If sales still don't work:
- Check browser console for errors (F12)
- Verify you ran the SQL script successfully
- Check Supabase logs for RLS policy violations

### If AI assistant doesn't respond:
- Verify `GROQ_API_KEY` is set in `.env.local`
- Check browser console for API errors
- Verify the dev server was restarted after adding the key

### If disposal doesn't work:
- Check browser console for errors
- Verify the SQL script updated batch policies
- Try refreshing the page

## Common Errors

### "new row violates row-level security policy"
- The SQL script didn't run successfully
- Re-run the `fix_all_issues.sql` script

### "GROQ_API_KEY not configured"
- The API key is missing from `.env.local`
- Add the key and restart the dev server

### "Failed to get AI response"
- Invalid Groq API key
- Rate limit exceeded (wait a moment and try again)
- Network connectivity issue

## Need Help?

If issues persist after following these steps:
1. Check the browser console (F12) for specific error messages
2. Check Supabase logs in the dashboard
3. Verify all environment variables are set correctly
4. Make sure the dev server was restarted after changes
