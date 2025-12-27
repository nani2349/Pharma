@echo off
echo ========================================
echo PharmaFlow Fix - Automated Setup
echo ========================================
echo.
echo Step 1: Environment Configuration
echo ✅ GROQ_API_KEY added to .env.local
echo.
echo Step 2: Dev Server
echo ✅ Dev server restarted with new API key
echo.
echo Step 3: Database Fix (REQUIRES YOUR ACTION)
echo ========================================
echo.
echo I cannot access your Supabase database directly.
echo You MUST run the SQL script manually:
echo.
echo 1. The SQL script is copied to your clipboard
echo 2. Opening Supabase dashboard now...
echo 3. Click SQL Editor -^> New Query
echo 4. Paste (Ctrl+V) and click Run
echo.
pause
echo.
echo Opening Supabase dashboard...
start https://supabase.com/dashboard
echo.
echo Copying SQL script to clipboard...
powershell -Command "Get-Content supabase\quick_fix.sql | Set-Clipboard"
echo ✅ SQL script is in your clipboard!
echo.
echo ========================================
echo NEXT STEPS:
echo ========================================
echo 1. Go to Supabase dashboard (just opened)
echo 2. Click "SQL Editor" in left sidebar
echo 3. Click "New Query"
echo 4. Paste (Ctrl+V)
echo 5. Click "Run"
echo 6. Look for success message
echo.
echo After running SQL, test these URLs:
echo - Sales: http://localhost:3000/dashboard/sales
echo - Disposal: http://localhost:3000/dashboard/management/expiring
echo - AI Assistant: http://localhost:3000/dashboard/assistant
echo.
pause
