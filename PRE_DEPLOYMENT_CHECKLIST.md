# ☑️ PRE-DEPLOYMENT CHECKLIST

## Before npm install

- [ ] Read `COMPLETION_SUMMARY.md`
- [ ] Read `QUICK_START.md`
- [ ] Understand architecture (read `README.md`)

## Installation Phase

- [ ] Download Node.js from https://nodejs.org/ (LTS version)
- [ ] Run installer with "Add to PATH" option
- [ ] Restart terminal/PowerShell after installation
- [ ] Verify: `node --version` (should show v18+)
- [ ] Verify: `npm --version` (should show 9+)

## Setup Phase

- [ ] Navigate to project folder:
  ```powershell
  cd "c:\Users\Evan\Downloads\dispute-management-updated\dispute-management"
  ```

- [ ] Install dependencies:
  ```powershell
  npm install
  ```
  Expected: 200+ packages, ~30 seconds

- [ ] Build TypeScript:
  ```powershell
  npm run build
  ```
  Expected: 0 errors, compiled to dist/

- [ ] Verify compilation:
  ```powershell
  Get-ChildItem dist/ | Measure-Object
  ```
  Expected: JavaScript files in dist/ folder

## Configuration Phase

- [ ] Create .env file:
  ```powershell
  Copy-Item ".env.example" ".env"
  ```

- [ ] Edit .env with minimum settings:
  - [ ] `DATABASE_URL` - Point to PostgreSQL
  - [ ] `JWT_SECRET` - Set a strong secret
  - [ ] `PORT` - Set to 3000 (or your preferred port)

- [ ] Advanced settings (optional):
  - [ ] `STRIPE_SECRET_KEY` - Get from Stripe dashboard
  - [ ] `STRIPE_PUBLISHABLE_KEY` - Get from Stripe
  - [ ] `STRIPE_WEBHOOK_SECRET` - Get from Stripe
  - [ ] Email settings for Nodemailer
  - [ ] AWS S3 credentials (or use Cloudflare R2)

## Database Phase

- [ ] Ensure PostgreSQL is installed
- [ ] Create database:
  ```sql
  CREATE DATABASE dispute_db;
  ```

- [ ] Run schema:
  ```powershell
  psql -U postgres -d dispute_db -f schema.sql
  ```

- [ ] Verify tables:
  ```powershell
  psql -U postgres -d dispute_db -c "\dt"
  ```
  Expected: 10+ tables listed

## Development Testing

- [ ] Start development server:
  ```powershell
  npm run dev
  ```
  Expected: "Server listening on http://0.0.0.0:3000"

- [ ] Open browser: http://localhost:3000
  Expected: Login page loads

- [ ] Create test account:
  - [ ] Email: test@example.com
  - [ ] Password: TestPassword123
  - [ ] Organization: Test Org
  - [ ] Workspace: Main

- [ ] Test Dashboard:
  - [ ] Dashboard loads with 0 disputes
  - [ ] Can navigate to different sections
  - [ ] Menu items are clickable

- [ ] Test Disputes:
  - [ ] Create a new dispute
  - [ ] See it in the list
  - [ ] View dispute details
  - [ ] Update status

- [ ] Test Evidence:
  - [ ] Upload evidence file
  - [ ] See it in evidence list
  - [ ] Try different file types

- [ ] Test Packets:
  - [ ] Select a dispute
  - [ ] Generate packet
  - [ ] See status message

- [ ] Test Billing:
  - [ ] View available plans
  - [ ] See current subscription status
  - [ ] Check usage statistics

- [ ] Test Settings:
  - [ ] View organization settings
  - [ ] Save changes

## Production Preparation

### Code Review
- [ ] Review `src/server.ts` for customization needs
- [ ] Check all environment variables are documented
- [ ] Verify all routes are secured with authentication
- [ ] Review error messages for security

### Security Review
- [ ] [ ] Change JWT_SECRET to random value (32+ characters)
- [ ] [ ] Set up HTTPS/SSL certificates
- [ ] [ ] Configure CORS for your domain(s)
- [ ] [ ] Enable rate limiting (optional)
- [ ] [ ] Review password requirements
- [ ] [ ] Test authorization (ensure users can't access others' data)

### Database Review
- [ ] [ ] Set up regular backups
- [ ] [ ] Create database user with limited privileges
- [ ] [ ] Set up read replicas (optional)
- [ ] [ ] Enable database encryption (optional)
- [ ] [ ] Test disaster recovery procedure

### Stripe Setup (if using billing)
- [ ] [ ] Get Stripe API keys
- [ ] [ ] Set up webhook endpoint
- [ ] [ ] Test webhook reception
- [ ] [ ] Create subscription plans
- [ ] [ ] Set up tax rates (if needed)
- [ ] [ ] Configure email templates

### Email Setup (optional)
- [ ] [ ] Configure SMTP credentials
- [ ] [ ] Test email sending
- [ ] [ ] Create email templates
- [ ] [ ] Set up email verification (if needed)

### Storage Setup (optional)
- [ ] [ ] Get AWS S3 or Cloudflare R2 credentials
- [ ] [ ] Create bucket
- [ ] [ ] Set up access policies
- [ ] [ ] Configure CORS on bucket
- [ ] [ ] Test file upload/download

### Monitoring Setup (optional)
- [ ] [ ] Set up error logging (Sentry, DataDog, etc.)
- [ ] [ ] Set up performance monitoring
- [ ] [ ] Set up uptime monitoring
- [ ] [ ] Set up alerts for critical errors
- [ ] [ ] Create dashboards

## Production Deployment

### Pre-Deployment
- [ ] All checklist items above completed
- [ ] Code tested locally and working
- [ ] All environment variables configured
- [ ] Database backups tested
- [ ] Disaster recovery plan documented

### Deployment Steps (Choose one)

**Option A: AWS EC2**
- [ ] Launch EC2 instance
- [ ] Install Node.js
- [ ] Clone repository
- [ ] Run npm install
- [ ] Configure environment
- [ ] Set up process manager (PM2)
- [ ] Set up Nginx/reverse proxy
- [ ] Configure SSL certificate
- [ ] Start server
- [ ] Monitor for issues

**Option B: Heroku**
- [ ] Create Heroku account
- [ ] Install Heroku CLI
- [ ] `heroku create your-app`
- [ ] Add PostgreSQL add-on: `heroku addons:create heroku-postgresql:standard-0`
- [ ] Set all environment variables: `heroku config:set VAR=value`
- [ ] Deploy: `git push heroku main`
- [ ] Monitor: `heroku logs --tail`

**Option C: Docker/Kubernetes**
- [ ] Build Docker image
- [ ] Push to registry
- [ ] Deploy to Kubernetes
- [ ] Set up ingress
- [ ] Configure SSL
- [ ] Set up monitoring

### Post-Deployment
- [ ] Verify server is running
- [ ] Test all endpoints work
- [ ] Monitor error logs
- [ ] Check performance metrics
- [ ] Verify database is backed up
- [ ] Test disaster recovery
- [ ] Set up monitoring alerts
- [ ] Document deployment process

## Ongoing Maintenance

### Daily
- [ ] Monitor error logs
- [ ] Check server health
- [ ] Review failed requests

### Weekly
- [ ] Review performance metrics
- [ ] Check database size
- [ ] Review security logs

### Monthly
- [ ] Review and update dependencies: `npm audit`
- [ ] Check for security vulnerabilities
- [ ] Test backup/restore procedure
- [ ] Review user feedback

### Quarterly
- [ ] Update npm packages: `npm update`
- [ ] Review code for optimization
- [ ] Plan feature updates
- [ ] Review security policies

## Success Indicators

After all steps above, you should have:

✅ Development server running locally at http://localhost:3000  
✅ Production server deployed and accessible  
✅ Database with all tables created  
✅ Users can register and login  
✅ Disputes can be created and managed  
✅ Evidence can be uploaded  
✅ Packets can be generated  
✅ Stripe billing integrated (if configured)  
✅ All endpoints returning correct responses  
✅ Errors logged properly  
✅ Database backups working  
✅ Monitoring alerts configured  

## Troubleshooting

If something doesn't work:

1. Check the documentation:
   - [ ] README.md
   - [ ] SETUP_GUIDE.md
   - [ ] FIXES_APPLIED.md

2. Check the logs:
   ```powershell
   npm run dev  # Shows server logs
   ```

3. Verify configuration:
   - [ ] Is .env file created?
   - [ ] Are all values correct?
   - [ ] Is DATABASE_URL valid?

4. Verify dependencies:
   ```powershell
   npm install  # Reinstall if needed
   npm list     # See installed versions
   ```

5. Test endpoints:
   - [ ] Use curl or Postman
   - [ ] Check response status codes
   - [ ] Look for error messages

6. Check database:
   ```powershell
   psql -U postgres -d dispute_db -c "SELECT * FROM users;"
   ```

---

## Timeline Estimate

- Installation: 15 minutes (includes Node.js install)
- Setup & Testing: 30 minutes
- Configuration: 20 minutes
- Database Setup: 10 minutes
- **Total to running**: ~1 hour 15 minutes

---

## Notes

- This checklist is comprehensive but you don't need to do everything at once
- Start with "Installation Phase" and "Setup Phase"
- Do "Configuration Phase" when you're ready to test
- "Production Deployment" is for when you're ready to go live
- "Ongoing Maintenance" is after you've launched

**Questions?** Check the documentation files or review the code - it's well-commented.

---

**Good luck! You've got this.** 🚀
