-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Table: sites (Projects/Construction sites for location grouping)
CREATE TABLE IF NOT EXISTS sites (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name VARCHAR(200) NOT NULL UNIQUE,
    location VARCHAR(300),
    status VARCHAR(20) DEFAULT 'active', -- 'active' | 'completed' | 'on_hold'
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Table: parties (Customers, Suppliers, Managers, etc.)
CREATE TABLE IF NOT EXISTS parties (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name VARCHAR(200) NOT NULL UNIQUE,
    type VARCHAR(30) DEFAULT 'customer', -- 'customer' | 'supplier' | 'manager' | 'both' | 'other'
    phone VARCHAR(20),
    notes TEXT,
    salary_type VARCHAR(20), -- 'daily' | 'monthly'
    daily_rate DECIMAL(12,2) DEFAULT 0.00,
    monthly_rate DECIMAL(12,2) DEFAULT 0.00,
    supplies_item VARCHAR(200), -- e.g. Plywood, Cement, Hardware
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Table: labourers (Dedicated Labour Directory & Attendance Management)
CREATE TABLE IF NOT EXISTS labourers (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    phone VARCHAR(20),
    rate_type VARCHAR(20) DEFAULT 'daily', -- 'daily' | 'monthly'
    daily_rate DECIMAL(12,2) DEFAULT 0.00,
    monthly_rate DECIMAL(12,2) DEFAULT 0.00,
    status VARCHAR(20) DEFAULT 'active', -- 'active' | 'gaon' | 'inactive'
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Table: attendance (Daily 1-Tap Attendance & Overtime Log)
CREATE TABLE IF NOT EXISTS attendance (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    labour_id UUID NOT NULL REFERENCES labourers(id) ON DELETE CASCADE,
    date DATE NOT NULL DEFAULT CURRENT_DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'present', -- 'present' (1.0) | 'half_day' (0.5) | 'absent' (0.0) | 'overtime'
    hours_ot DECIMAL(4,2) DEFAULT 0.00,
    site_name VARCHAR(200),
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(labour_id, date)
);

-- Migrations for existing tables
ALTER TABLE parties ADD COLUMN IF NOT EXISTS salary_type VARCHAR(20);
ALTER TABLE parties ADD COLUMN IF NOT EXISTS daily_rate DECIMAL(12,2) DEFAULT 0.00;
ALTER TABLE parties ADD COLUMN IF NOT EXISTS monthly_rate DECIMAL(12,2) DEFAULT 0.00;
ALTER TABLE parties ADD COLUMN IF NOT EXISTS supplies_item VARCHAR(200);

-- Table: assets (Equipment & Tool Lending Tracking)
CREATE TABLE IF NOT EXISTS assets (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    asset_name VARCHAR(200) NOT NULL,
    code_or_serial VARCHAR(100),
    current_party_name VARCHAR(200),
    current_site_name VARCHAR(200),
    status VARCHAR(20) DEFAULT 'available',
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Table: entries (Daily Business Ledger)
CREATE TABLE IF NOT EXISTS entries (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    date DATE NOT NULL DEFAULT CURRENT_DATE,
    type VARCHAR(30) NOT NULL, 
    party_name VARCHAR(200),
    site_name VARCHAR(200),
    amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    asset_name VARCHAR(200),
    description TEXT,
    category VARCHAR(100),
    status VARCHAR(20) DEFAULT 'pending',
    source VARCHAR(20) DEFAULT 'manual',
    raw_message TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_entries_date ON entries(date);
CREATE INDEX IF NOT EXISTS idx_entries_type ON entries(type);
CREATE INDEX IF NOT EXISTS idx_entries_status ON entries(status);
CREATE INDEX IF NOT EXISTS idx_entries_party_name ON entries(party_name);
CREATE INDEX IF NOT EXISTS idx_entries_site_name ON entries(site_name);
CREATE INDEX IF NOT EXISTS idx_attendance_date ON attendance(date);
CREATE INDEX IF NOT EXISTS idx_attendance_labour_id ON attendance(labour_id);

-- Helper RPC Function for Python SQL Execution
CREATE OR REPLACE FUNCTION exec_sql(sql_query text)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  result json;
BEGIN
  EXECUTE 'SELECT json_agg(t) FROM (' || sql_query || ') t' INTO result;
  RETURN COALESCE(result, '[]'::json);
END;
$$;
