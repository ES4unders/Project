# Dispute Management System

A production-ready platform for managing customer disputes, collecting evidence, and generating professional PDF packets for chargeback defense.

## Features

### Core Functionality
- **Dispute Management** - Create, track, and manage disputes with full lifecycle support
- **Evidence Collection** - Upload and organize evidence items (invoices, receipts, emails, documents)
- **Automated Packet Generation** - Generate professional PDF evidence packets with AI-powered summaries
- **Role-Based Access Control** - Org and workspace-level permissions with granular role management
- **Real-time Notifications** - Email notifications for dispute updates and events

### Enterprise Features
- **Stripe Integration** - Complete billing and subscription management
- **Third-party Integrations** - Slack, Zapier, HubSpot connectors
- **Advanced Analytics** - Dashboard with usage stats and performance metrics
- **Audit Logging** - Complete audit trail of all actions
- **API-First Design** - RESTful API for programmatic access

## Tech Stack

### Backend
- **Fastify** - High-performance Node.js web framework
- **PostgreSQL** - Robust relational database
- **TypeScript** - Type-safe development
- **Stripe** - Payment processing and subscriptions
- **pg-boss** - Background job queue
- **Nodemailer** - Email delivery

### Frontend
- **Vanilla JavaScript** - No framework overhead
- **Responsive HTML/CSS** - Mobile-friendly UI
- **Real-time Updates** - Polling for live packet generation status

## Quick Start

### Prerequisites
- Node.js 16+
- PostgreSQL 12+
- Stripe account (for billing)

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd dispute-management
```

2. Install dependencies:
```bash
npm install
```

3. Set up environment variables:
```bash
cp .env.example .env
# Edit .env with your configuration
```

4. Initialize the database:
```bash
psql -f schema.sql
```

5. Start the development server:
```bash
npm run dev
```

The application will be available at `http://localhost:3000`

## API Endpoints

### Authentication
- `POST /auth/register` - Create new account
- `POST /auth/login` - Login to account
- `POST /auth/refresh` - Refresh JWT token
- `GET /auth/me` - Get current user

### Disputes
- `GET /disputes` - List disputes with filters
- `GET /disputes/:id` - Get dispute details
- `POST /disputes/:id/attach-evidence` - Attach evidence items
- `POST /disputes/:id/generate-packet` - Generate PDF packet

### Evidence
- `POST /evidence` - Upload evidence item
- `GET /evidence/presign` - Get upload URL
- `GET /evidence/download` - Get download URL

### Billing
- `GET /billing/plans` - Available pricing plans
- `GET /billing/subscription` - Current subscription
- `POST /billing/subscribe` - Create/upgrade subscription
- `POST /billing/cancel` - Cancel subscription
- `GET /billing/usage` - Usage statistics

### Integrations
- `GET /integrations` - List integrations
- `POST /integrations` - Add integration
- `PUT /integrations/:id` - Update integration
- `DELETE /integrations/:id` - Remove integration

## Configuration

### Environment Variables

See `.env.example` for the full list. Key variables:

- **DATABASE_URL** - PostgreSQL connection (omit for mock DB in development)
- **JWT_SECRET** - Required for auth
- **STRIPE_SECRET_KEY**, **STRIPE_WEBHOOK_SECRET** - Billing and dispute webhooks
- **STRIPE_PRICE_STARTER**, **STRIPE_PRICE_PRO**, **STRIPE_PRICE_ENTERPRISE** - Create products in Stripe Dashboard, then set these Price IDs
- **STRIPE_DEFAULT_ORG_ID**, **STRIPE_DEFAULT_WORKSPACE_ID** - For dispute webhook (single-tenant): org and workspace for incoming Stripe disputes. Ensure a Stripe integration exists for that workspace.
- **AWS_*** or **S3_*** - Storage (S3/R2). Use AWS_* for S3, or S3_* with S3_ENDPOINT for Cloudflare R2

## Database Schema

See `schema.sql` for complete database structure. Key tables:

- `users` - User accounts
- `organisations` - Organisation accounts
- `workspaces` - Team workspaces
- `disputes` - Customer disputes
- `evidence_items` - Evidence files and documents
- `packet_versions` - Generated PDF packets
- `integrations` - Third-party integrations
- `subscriptions` - Stripe subscriptions

## Pricing Plans

### Starter - $29/month
- 10 disputes/month
- Basic reporting
- Email support

### Pro - $99/month
- Unlimited disputes
- AI-powered summaries
- Third-party integrations
- Priority support

### Enterprise
- Custom features
- Dedicated account manager
- SLA

## Deployment

### Production Build
```bash
npm run build
npm start
```

### Railway Deployment (Recommended for MVP)

Railway provides PostgreSQL + Node hosting with minimal setup. Use a subdomain (e.g. `your-app.up.railway.app`) or add a custom domain later.

1. **Create project** at [railway.app](https://railway.app)
2. **Add services:** PostgreSQL (from template) + Web Service (from GitHub repo)
3. **Configure Web Service:**
   - Build: `npm run build`
   - Start: `npm start`
   - Root: project root
4. **Environment variables** (Railway dashboard):
   - `DATABASE_URL` - Auto-injected from PostgreSQL add-on
   - `JWT_SECRET` - Generate: `openssl rand -hex 32`
   - `STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET`, `STRIPE_BILLING_WEBHOOK_SECRET`
   - `STRIPE_PRICE_STARTER`, `STRIPE_PRICE_PRO`, `STRIPE_PRICE_ENTERPRISE`
   - `APP_URL` - Your Railway URL (e.g. `https://your-app.up.railway.app`)
   - `NODE_ENV` - `production`
   - `AWS_*` or `S3_*` - For evidence/packet storage (Cloudflare R2 or S3)
5. **Run schema:** Get `DATABASE_URL` from Railway PostgreSQL variables, then run `psql $DATABASE_URL -f schema.sql` locally, or use Railway CLI: `railway run -- psql -f schema.sql` (runs with project env)
6. **Stripe webhooks:** Add endpoints for `/billing/webhook` and `/webhooks/stripe` using your Railway URL

See [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md) for full checklist.

### Docker Deployment
```bash
docker build -t dispute-management .
docker run -p 3000:3000 --env-file .env dispute-management
```

### Environment Setup
1. Set all required environment variables (see `.env.example`)
2. Initialize PostgreSQL: `psql -f schema.sql`
3. Create Stripe products and set STRIPE_PRICE_* env vars
4. Configure Stripe webhooks (disputes + billing) and set STRIPE_WEBHOOK_SECRET
5. Set up S3/R2 bucket and credentials
6. For dispute webhook: create an org, workspace, and Stripe integration; set STRIPE_DEFAULT_ORG_ID and STRIPE_DEFAULT_WORKSPACE_ID

## Security Considerations

- All passwords hashed with Argon2
- JWT tokens with 15-minute expiration
- Workspace and org isolation enforced
- CORS enabled for frontend access
- Rate limiting recommended for production
- SQL injection prevention via parameterized queries
- HTTPS required in production

## Support & Documentation

For detailed documentation, see:
- [Stripe Setup Guide](docs/STRIPE_SETUP.md) - Create products, prices, and webhooks
- [Deployment Checklist](docs/DEPLOYMENT.md) - Production deployment steps
- Database Schema: `schema.sql`

## License

MIT License - see LICENSE file for details

## Contributing

Contributions welcome! Please submit pull requests with:
- Clear commit messages
- Test coverage
- Updated documentation

## Contact

For support, email: support@disputemanagement.com
