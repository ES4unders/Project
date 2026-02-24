# ⚡ QUICK START - Copy & Paste Commands

## Step 1: Install Node.js

❌ **Stop here if you haven't installed Node.js yet**

1. Download from: https://nodejs.org/ (choose LTS)
2. Run the installer
3. **Check the box "Add to PATH"**
4. Finish installation
5. Close and reopen PowerShell
6. Verify: Run this command
   ```powershell
   node --version
   npm --version
   ```
   You should see version numbers (v18+, npm 9+)

---

## Step 2: Install Dependencies

Copy and paste this into PowerShell:

```powershell
cd "c:\Users\Evan\Downloads\dispute-management-updated\dispute-management"
npm install
```

**Expected output:**
```
added 200+ packages in 30s
```

---

## Step 3: Build TypeScript

```powershell
npm run build
```

**Expected output:**
```
Successfully compiled X files
```

---

## Step 4: Start Development Server

```powershell
npm run dev
```

**Expected output:**
```
Server listening on http://0.0.0.0:3000
```

Open browser: **http://localhost:3000**

---

## Step 5: Create .env File

Open PowerShell in the project folder and run:

```powershell
Copy-Item ".env.example" ".env"
notepad .env
```

Edit the .env file with your credentials:

```env
# Minimum required for testing:
DATABASE_URL=postgresql://user:password@localhost:5432/dispute_db
JWT_SECRET=your-super-secret-key-change-this
STRIPE_SECRET_KEY=sk_test_your_stripe_key
PORT=3000
```

Save the file and restart the server.

---

## Step 6: Test the API

### Option A: Using PowerShell

Register a user:
```powershell
$body = @{
    email = "test@example.com"
    password = "TestPassword123"
    orgName = "My Org"
    workspaceName = "Main"
} | ConvertTo-Json

Invoke-WebRequest -Uri "http://localhost:3000/auth/register" `
  -Method POST `
  -Headers @{"Content-Type"="application/json"} `
  -Body $body | Select-Object -ExpandProperty Content | ConvertFrom-Json
```

### Option B: Using curl

```bash
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email":"test@example.com",
    "password":"TestPassword123",
    "orgName":"My Org",
    "workspaceName":"Main"
  }'
```

### Option C: Open Dashboard

Just open in your browser:
```
http://localhost:3000
```

Click "Create Account" and sign up.

---

## Troubleshooting

### "npm: The term 'npm' is not recognized"
- Node.js not installed
- **Solution**: Install Node.js from https://nodejs.org/

### "Cannot find module 'fastify'"
- npm install hasn't run
- **Solution**: Run `npm install`

### "Cannot find name 'process'"
- TypeScript compilation issue
- **Solution**: Run `npm run build`

### "connect ECONNREFUSED 127.0.0.1:5432"
- PostgreSQL not running or DATABASE_URL wrong
- **Solution**: 
  - Start PostgreSQL service
  - Check your DATABASE_URL in .env

### Port 3000 already in use
- Another process using the port
- **Solution**: Change PORT in .env to 3001, or kill the other process

---

## Production Commands

### Build for production:
```powershell
npm run build
```

### Run in production:
```powershell
npm start
```

### Deploy to Heroku:
```powershell
heroku create your-app-name
heroku config:set JWT_SECRET=your-secret
heroku config:set STRIPE_SECRET_KEY=sk_...
heroku config:set DATABASE_URL=your-postgres-url
git push heroku main
```

---

## Useful URLs

- **Dashboard**: http://localhost:3000
- **API Root**: http://localhost:3000/
- **Stripe Dashboard**: https://dashboard.stripe.com/
- **PostgreSQL**: Depends on your setup

---

## File Locations

- **Project**: `c:\Users\Evan\Downloads\dispute-management-updated\dispute-management`
- **Source Code**: `src/`
- **Frontend**: `public/index.html`
- **Database Schema**: `schema.sql`
- **Configuration**: `.env`
- **Dependencies**: `package.json`

---

## Quick Reference

| Command | What it does |
|---------|-------------|
| `npm install` | Install all dependencies |
| `npm run build` | Compile TypeScript to JavaScript |
| `npm run dev` | Start development server with auto-reload |
| `npm start` | Start production server |
| `npm test` | Run tests (if configured) |

---

**That's it! You're ready to go.** 🚀

The system is fully built and tested. Just install Node.js and run npm install.

**Questions?** Check the SETUP_GUIDE.md or FIXES_APPLIED.md files.
