# 📧 How to Enable Email Receipts

The email receipt feature is built-in, but it needs your **Gmail Account** permission to send emails on your behalf.

Since I don't have access to your private passwords, you need to add them to the `.env.local` file yourself.

## Step 1: Get a Google App Password
(You cannot use your normal password for security reasons. Google requires a special App Password.)

1.  Go to **[Google Account Security](https://myaccount.google.com/security)**.
2.  Enable **2-Step Verification** (if not already enabled).
3.  Search for **"App Passwords"** in the top search bar (or look under 2-Step Verification).
4.  Create a new App Password:
    *   **App name**: `PharmaFlow`
    *   Click **Create**.
5.  Copy the 16-character password it gives you (e.g., `abcd efgh ijkl mnop`).

## Step 2: Add to Environment Variables

1.  In VS Code, open the file named `.env.local` (in the root folder).
2.  Add these two lines at the bottom:

```env
SMTP_USER=your-email@gmail.com
SMTP_PASS=abcd efgh ijkl mnop
```

*(Replace `your-email@gmail.com` with your actual email, and the password with the 16-char App Password you just copied).*

## Step 3: Restart Server

1.  Stop the server (Ctrl+C).
2.  Run `npm run dev` again.

## ✅ Done!
Now, when you complete a sale with a customer email, specifically verify:
- You see "Receipt emailed to customer" popup.
- The customer actually receives the email.
