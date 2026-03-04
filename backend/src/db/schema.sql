-- I am OK — database schema
-- Run this to create tables (e.g. psql -f schema.sql)

CREATE TYPE user_state AS ENUM ('ACTIVE', 'WARNING', 'EXPIRED', 'DURESS_TRIGGERED');
CREATE TYPE message_type AS ENUM ('basic', 'custom', 'duress');
CREATE TYPE subscription_tier AS ENUM ('free', 'premium');

CREATE TABLE "user" (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  telegram_id BIGINT UNIQUE NOT NULL,
  pin_hash TEXT,
  duress_pin_hash TEXT,
  state user_state NOT NULL DEFAULT 'ACTIVE',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  last_ok_at TIMESTAMPTZ
);

CREATE TABLE subscription (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
  tier subscription_tier NOT NULL DEFAULT 'free',
  valid_until TIMESTAMPTZ,
  UNIQUE(user_id)
);

CREATE TABLE message_template (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
  type message_type NOT NULL,
  body_plain TEXT,
  body_encrypted BYTEA,
  body_iv BYTEA,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE contact (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  telegram_id BIGINT,
  telegram_username TEXT,
  notification_type TEXT NOT NULL DEFAULT 'default',
  message_template_id UUID REFERENCES message_template(id) ON DELETE SET NULL,
  encrypted_key_hex TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE timer (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
  interval_seconds INTEGER NOT NULL,
  is_enabled BOOLEAN NOT NULL DEFAULT true,
  expires_at TIMESTAMPTZ,
  message_template_id UUID REFERENCES message_template(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE event_log (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES "user"(id) ON DELETE CASCADE,
  event_type TEXT NOT NULL,
  payload JSONB,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_user_telegram ON "user"(telegram_id);
CREATE INDEX idx_contact_user ON contact(user_id);
CREATE INDEX idx_timer_user_expires ON timer(user_id, expires_at) WHERE is_enabled = true;
CREATE INDEX idx_timer_expires ON timer(expires_at) WHERE is_enabled = true AND expires_at IS NOT NULL;
CREATE INDEX idx_event_log_user ON event_log(user_id, created_at DESC);
