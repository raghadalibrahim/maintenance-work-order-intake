CREATE TABLE IF NOT EXISTS maintenance_sites (
  site_code text PRIMARY KEY CHECK (site_code ~ '^[A-Z0-9][A-Z0-9-]{1,39}$'),
  site_name text NOT NULL CHECK (btrim(site_name) <> ''),
  active boolean NOT NULL DEFAULT true
);

CREATE TABLE IF NOT EXISTS maintenance_site_senders (
  site_code text NOT NULL REFERENCES maintenance_sites(site_code),
  sender_email text NOT NULL CHECK (sender_email = lower(btrim(sender_email)) AND sender_email LIKE '%@%'),
  PRIMARY KEY (site_code, sender_email)
);

CREATE TABLE IF NOT EXISTS maintenance_intake (
  mailbox_key text NOT NULL,
  message_id text NOT NULL,
  state text NOT NULL CHECK (state IN ('draft', 'needs_review')),
  reason text NOT NULL,
  sender_email text,
  site_code text REFERENCES maintenance_sites(site_code),
  subject text,
  description text,
  source_url text NOT NULL,
  recorded_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (mailbox_key, message_id)
);
