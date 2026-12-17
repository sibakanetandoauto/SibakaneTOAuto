-- Sibakane T & O Auto — Cloudflare D1 schema
-- Safe to re-run: all tables and indexes use IF NOT EXISTS.

PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  email TEXT NOT NULL COLLATE NOCASE UNIQUE,
  password_hash TEXT NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('admin', 'hunter', 'dealership')),
  active INTEGER NOT NULL DEFAULT 1 CHECK (active IN (0, 1)),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS hunters (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL UNIQUE,
  name TEXT NOT NULL,
  phone TEXT,
  area TEXT,
  active INTEGER NOT NULL DEFAULT 1 CHECK (active IN (0, 1)),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS dealerships (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  email TEXT NOT NULL COLLATE NOCASE UNIQUE,
  phone TEXT,
  location TEXT,
  active INTEGER NOT NULL DEFAULT 1 CHECK (active IN (0, 1)),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS leads (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  lead_reference TEXT NOT NULL UNIQUE,
  hunter_id INTEGER NOT NULL,
  dealership_id INTEGER,
  customer_name TEXT NOT NULL,
  customer_phone TEXT NOT NULL,
  customer_email TEXT,
  customer_area TEXT,
  vehicle_interest TEXT NOT NULL,
  vehicle_type TEXT,
  notes TEXT,
  status TEXT NOT NULL DEFAULT 'pending'
    CHECK (status IN (
      'new', 'pending', 'approved', 'declined', 'assigned',
      'contacted', 'qualified', 'interested', 'appointment',
      'test_drive', 'negotiating', 'sold', 'lost', 'cancelled'
    )),
  commission_amount REAL NOT NULL DEFAULT 0 CHECK (commission_amount >= 0),
  commission_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (commission_status IN ('pending', 'payable', 'paid')),
  approved_at TEXT,
  assigned_at TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (hunter_id) REFERENCES hunters(id) ON DELETE RESTRICT,
  FOREIGN KEY (dealership_id) REFERENCES dealerships(id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS activity_log (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER,
  lead_id INTEGER,
  action TEXT NOT NULL,
  details TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
  FOREIGN KEY (lead_id) REFERENCES leads(id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS sessions (
  id TEXT PRIMARY KEY,
  user_id INTEGER NOT NULL,
  expires_at TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_users_role_active
  ON users(role, active);
CREATE INDEX IF NOT EXISTS idx_hunters_user
  ON hunters(user_id);
CREATE INDEX IF NOT EXISTS idx_hunters_active
  ON hunters(active);
CREATE INDEX IF NOT EXISTS idx_dealerships_active
  ON dealerships(active);
CREATE INDEX IF NOT EXISTS idx_leads_reference
  ON leads(lead_reference);
CREATE INDEX IF NOT EXISTS idx_leads_hunter
  ON leads(hunter_id, id DESC);
CREATE INDEX IF NOT EXISTS idx_leads_dealership
  ON leads(dealership_id, id DESC);
CREATE INDEX IF NOT EXISTS idx_leads_status
  ON leads(status);
CREATE INDEX IF NOT EXISTS idx_leads_commission
  ON leads(commission_status);
CREATE INDEX IF NOT EXISTS idx_activity_log_user
  ON activity_log(user_id, id DESC);
CREATE INDEX IF NOT EXISTS idx_activity_log_lead
  ON activity_log(lead_id);
CREATE INDEX IF NOT EXISTS idx_sessions_user
  ON sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_sessions_expires
  ON sessions(expires_at);
