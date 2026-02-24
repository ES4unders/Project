-- Dispute Management System Database Schema
--
-- This SQL file defines the core database objects required to run the
-- multi-tenant dispute management system described in the specifications.
-- It includes custom enumerations, tables, indexes and a basic tenant
-- isolation policy using row-level security. Adjust or extend as needed.

-- Enable useful extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";
CREATE EXTENSION IF NOT EXISTS "citext";

-- Enumerations for roles and statuses
CREATE TYPE user_role AS ENUM ('owner','admin','analyst','read_only');
CREATE TYPE dispute_status AS ENUM (
  'open', 'needs_evidence', 'ready_for_packet', 'submitted', 'won', 'lost', 'warning_closed', 'closed'
);
CREATE TYPE evidence_type AS ENUM (
  'document','image','tracking_event','communication_log','policy_snapshot','metadata'
);
CREATE TYPE packet_status AS ENUM ('draft','generating','ready','failed');
CREATE TYPE notification_channel AS ENUM ('email');

-- Organisations
CREATE TABLE organisations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  billing_email text,
  stripe_customer_id text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX organisations_name_idx ON organisations (name);

-- Workspaces belonging to organisations
CREATE TABLE workspaces (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id uuid NOT NULL REFERENCES organisations(id) ON DELETE CASCADE,
  name text NOT NULL,
  slug text NOT NULL,
  timezone text NOT NULL DEFAULT 'UTC',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (org_id, slug)
);
CREATE INDEX workspaces_org_idx ON workspaces (org_id);

-- Users
CREATE TABLE users (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email citext NOT NULL UNIQUE,
  password_hash text NOT NULL,
  full_name text,
  is_active boolean NOT NULL DEFAULT true,
  last_login_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- Organisation-level memberships
CREATE TABLE organisation_memberships (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id uuid NOT NULL REFERENCES organisations(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  role user_role NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (org_id, user_id)
);
CREATE INDEX org_memberships_user_idx ON organisation_memberships (user_id);
CREATE INDEX org_memberships_org_idx ON organisation_memberships (org_id);

-- Workspace-level memberships (optional but recommended)
CREATE TABLE workspace_memberships (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id uuid NOT NULL REFERENCES organisations(id) ON DELETE CASCADE,
  workspace_id uuid NOT NULL REFERENCES workspaces(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  role user_role NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (workspace_id, user_id)
);
CREATE INDEX ws_memberships_ws_idx ON workspace_memberships (workspace_id);

-- Third-party integrations (e.g., Stripe)
CREATE TABLE integrations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id uuid NOT NULL REFERENCES organisations(id) ON DELETE CASCADE,
  workspace_id uuid NOT NULL REFERENCES workspaces(id) ON DELETE CASCADE,
  provider text NOT NULL CHECK (provider IN ('stripe')),
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active','disabled')),
  config jsonb NOT NULL DEFAULT '{}'::jsonb,
  secrets_ref text,
  stripe_account_id text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (workspace_id, provider)
);
CREATE INDEX integrations_org_ws_idx ON integrations (org_id, workspace_id);

-- Disputes received from external providers
CREATE TABLE disputes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id uuid NOT NULL REFERENCES organisations(id) ON DELETE CASCADE,
  workspace_id uuid NOT NULL REFERENCES workspaces(id) ON DELETE CASCADE,
  integration_id uuid NOT NULL REFERENCES integrations(id) ON DELETE RESTRICT,
  provider text NOT NULL DEFAULT 'stripe',
  provider_dispute_id text NOT NULL,
  provider_charge_id text,
  provider_payment_intent_id text,
  reason_code text NOT NULL,
  status dispute_status NOT NULL,
  amount bigint NOT NULL,
  currency text NOT NULL,
  respond_by timestamptz,
  evidence_due_at timestamptz,
  closed_at timestamptz,
  customer_email text,
  order_ref text,
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  last_provider_snapshot jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (integration_id, provider_dispute_id)
);
CREATE INDEX disputes_org_ws_idx ON disputes (org_id, workspace_id);
CREATE INDEX disputes_deadline_idx ON disputes (workspace_id, evidence_due_at) WHERE evidence_due_at IS NOT NULL;
CREATE INDEX disputes_status_idx ON disputes (workspace_id, status);

-- Webhook and internal event log for disputes
CREATE TABLE dispute_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id uuid NOT NULL REFERENCES organisations(id) ON DELETE CASCADE,
  workspace_id uuid NOT NULL REFERENCES workspaces(id) ON DELETE CASCADE,
  dispute_id uuid REFERENCES disputes(id) ON DELETE SET NULL,
  integration_id uuid NOT NULL REFERENCES integrations(id) ON DELETE RESTRICT,
  provider_event_id text NOT NULL,
  event_type text NOT NULL,
  payload jsonb NOT NULL,
  received_at timestamptz NOT NULL DEFAULT now(),
  processed_at timestamptz,
  processing_status text NOT NULL DEFAULT 'pending' CHECK (processing_status IN ('pending','processed','failed')),
  error text,
  UNIQUE (integration_id, provider_event_id)
);
CREATE INDEX dispute_events_dispute_idx ON dispute_events (dispute_id, received_at DESC);
CREATE INDEX dispute_events_pending_idx ON dispute_events (processing_status, received_at) WHERE processing_status='pending';

-- Evidence templates used to assemble packets
CREATE TABLE evidence_templates (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id uuid NOT NULL REFERENCES organisations(id) ON DELETE CASCADE,
  workspace_id uuid NOT NULL REFERENCES workspaces(id) ON DELETE CASCADE,
  name text NOT NULL,
  provider text NOT NULL DEFAULT 'stripe',
  reason_code text NOT NULL,
  version int NOT NULL DEFAULT 1,
  template jsonb NOT NULL,
  is_active boolean NOT NULL DEFAULT true,
  created_by uuid REFERENCES users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (workspace_id, provider, reason_code, version)
);
CREATE INDEX evidence_templates_reason_idx ON evidence_templates (workspace_id, reason_code) WHERE is_active=true;

-- Evidence items attached to disputes
CREATE TABLE evidence_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id uuid NOT NULL REFERENCES organisations(id) ON DELETE CASCADE,
  workspace_id uuid NOT NULL REFERENCES workspaces(id) ON DELETE CASCADE,
  dispute_id uuid NOT NULL REFERENCES disputes(id) ON DELETE CASCADE,
  type evidence_type NOT NULL,
  title text NOT NULL,
  description text,
  source text NOT NULL DEFAULT 'user' CHECK (source IN ('user','system','stripe_import')),
  tags text[] NOT NULL DEFAULT '{}'::text[],
  file_object_key text,
  file_mime text,
  file_size bigint,
  file_sha256 bytea,
  page_count int,
  data jsonb NOT NULL DEFAULT '{}'::jsonb,
  is_redacted boolean NOT NULL DEFAULT false,
  created_by uuid REFERENCES users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX evidence_items_dispute_idx ON evidence_items (dispute_id, created_at DESC);
CREATE INDEX evidence_items_sha_idx ON evidence_items (dispute_id, file_sha256) WHERE file_sha256 IS NOT NULL;
CREATE INDEX evidence_items_type_idx ON evidence_items (dispute_id, type);

-- Evidence packets summarising groups of evidence items
CREATE TABLE evidence_packets (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id uuid NOT NULL REFERENCES organisations(id) ON DELETE CASCADE,
  workspace_id uuid NOT NULL REFERENCES workspaces(id) ON DELETE CASCADE,
  dispute_id uuid NOT NULL REFERENCES disputes(id) ON DELETE CASCADE,
  status packet_status NOT NULL DEFAULT 'draft',
  latest_version_id uuid,
  completeness_score int NOT NULL DEFAULT 0,
  missing_critical jsonb NOT NULL DEFAULT '[]'::jsonb,
  created_by uuid REFERENCES users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (dispute_id)
);
CREATE INDEX evidence_packets_status_idx ON evidence_packets (workspace_id, status);

-- Versioned PDF packets
CREATE TABLE packet_versions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id uuid NOT NULL REFERENCES organisations(id) ON DELETE CASCADE,
  workspace_id uuid NOT NULL REFERENCES workspaces(id) ON DELETE CASCADE,
  packet_id uuid NOT NULL REFERENCES evidence_packets(id) ON DELETE CASCADE,
  version int NOT NULL,
  status packet_status NOT NULL DEFAULT 'generating',
  template_id uuid REFERENCES evidence_templates(id) ON DELETE SET NULL,
  reason_code text NOT NULL,
  summary_text text,
  assembly_plan jsonb NOT NULL,
  included_evidence_ids uuid[] NOT NULL DEFAULT '{}'::uuid[],
  pdf_object_key text,
  pdf_sha256 bytea,
  export_bundle_key text,
  generated_by uuid REFERENCES users(id) ON DELETE SET NULL,
  generated_at timestamptz,
  error text,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (packet_id, version)
);
CREATE INDEX packet_versions_packet_idx ON packet_versions (packet_id, version DESC);

-- Audit log capturing key actions and changes
CREATE TABLE audit_logs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id uuid NOT NULL REFERENCES organisations(id) ON DELETE CASCADE,
  workspace_id uuid NOT NULL REFERENCES workspaces(id) ON DELETE CASCADE,
  actor_user_id uuid REFERENCES users(id) ON DELETE SET NULL,
  actor_type text NOT NULL DEFAULT 'user' CHECK (actor_type IN ('user','system','api_key')),
  action text NOT NULL,
  entity_type text NOT NULL,
  entity_id uuid,
  ip inet,
  user_agent text,
  before jsonb,
  after jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX audit_logs_ws_time_idx ON audit_logs (workspace_id, created_at DESC);
CREATE INDEX audit_logs_entity_idx ON audit_logs (entity_type, entity_id);

-- Notification scheduling for alerts and reminders
CREATE TABLE notifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id uuid NOT NULL REFERENCES organisations(id) ON DELETE CASCADE,
  workspace_id uuid NOT NULL REFERENCES workspaces(id) ON DELETE CASCADE,
  user_id uuid REFERENCES users(id) ON DELETE CASCADE,
  channel notification_channel NOT NULL DEFAULT 'email',
  type text NOT NULL,
  payload jsonb NOT NULL DEFAULT '{}'::jsonb,
  scheduled_for timestamptz NOT NULL,
  sent_at timestamptz,
  status text NOT NULL DEFAULT 'queued' CHECK (status IN ('queued','sent','failed','canceled')),
  error text,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX notifications_due_idx ON notifications (status, scheduled_for) WHERE status='queued';

-- Sessions table to store hashed refresh tokens for JWT refresh. Useful for revocation and tracking.
CREATE TABLE user_sessions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  refresh_token_hash text NOT NULL,
  ip inet,
  user_agent text,
  created_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz NOT NULL
);
CREATE INDEX user_sessions_user_idx ON user_sessions (user_id);

-- Invites table for organisation invitations. Stores email, role and optional workspace assignments.
CREATE TABLE invites (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id uuid NOT NULL REFERENCES organisations(id) ON DELETE CASCADE,
  invited_email citext NOT NULL,
  role user_role NOT NULL DEFAULT 'analyst',
  workspace_ids uuid[] NOT NULL DEFAULT '{}'::uuid[],
  token text NOT NULL,
  accepted boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz NOT NULL
);
CREATE INDEX invites_org_idx ON invites (org_id);

-- Subscriptions for billing (Stripe)
CREATE TABLE subscriptions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id uuid NOT NULL REFERENCES organisations(id) ON DELETE CASCADE,
  stripe_subscription_id text NOT NULL UNIQUE,
  status text NOT NULL,
  current_period_end timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX subscriptions_org_idx ON subscriptions (org_id);

-- Enable row level security on tenant-owned tables. Policies should be added per table to enforce
-- that a session can only access rows belonging to the current organisation. The application
-- must set `SET LOCAL app.org_id` at the beginning of each request.
ALTER TABLE organisations ENABLE ROW LEVEL SECURITY;
ALTER TABLE workspaces ENABLE ROW LEVEL SECURITY;
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE organisation_memberships ENABLE ROW LEVEL SECURITY;
ALTER TABLE workspace_memberships ENABLE ROW LEVEL SECURITY;
ALTER TABLE integrations ENABLE ROW LEVEL SECURITY;
ALTER TABLE disputes ENABLE ROW LEVEL SECURITY;
ALTER TABLE dispute_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE evidence_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE evidence_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE evidence_packets ENABLE ROW LEVEL SECURITY;
ALTER TABLE packet_versions ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- Enable RLS on new tables
ALTER TABLE user_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE invites ENABLE ROW LEVEL SECURITY;

-- RLS policies for tenant isolation (defense-in-depth when app.org_id is set)
CREATE POLICY disputes_isolation ON disputes
  USING (org_id = current_setting('app.org_id')::uuid);

CREATE POLICY workspaces_isolation ON workspaces
  USING (org_id = current_setting('app.org_id')::uuid);

CREATE POLICY evidence_items_isolation ON evidence_items
  USING (org_id = current_setting('app.org_id')::uuid);

CREATE POLICY evidence_packets_isolation ON evidence_packets
  USING (org_id = current_setting('app.org_id')::uuid);

CREATE POLICY packet_versions_isolation ON packet_versions
  USING (org_id = current_setting('app.org_id')::uuid);

CREATE POLICY integrations_isolation ON integrations
  USING (org_id = current_setting('app.org_id')::uuid);

CREATE POLICY subscriptions_isolation ON subscriptions
  USING (org_id = current_setting('app.org_id')::uuid);

CREATE POLICY dispute_events_isolation ON dispute_events
  USING (org_id = current_setting('app.org_id')::uuid);

CREATE POLICY evidence_templates_isolation ON evidence_templates
  USING (org_id = current_setting('app.org_id')::uuid);

CREATE POLICY audit_logs_isolation ON audit_logs
  USING (org_id = current_setting('app.org_id')::uuid);

CREATE POLICY notifications_isolation ON notifications
  USING (org_id = current_setting('app.org_id')::uuid);