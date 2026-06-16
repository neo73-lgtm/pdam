-- ============================================================
-- MIGRATION: MySQL -> PostgreSQL (Supabase)
-- Jalankan SQL ini di Supabase SQL Editor
-- ============================================================

-- 1. ENUM types (mengganti ENUM MySQL)
CREATE TYPE user_role AS ENUM ('admin', 'warga');
CREATE TYPE bill_status AS ENUM ('lunas', 'belum', 'pending');
CREATE TYPE payment_method AS ENUM ('qris', 'tunai');
CREATE TYPE payment_status AS ENUM ('pending', 'verified', 'rejected');

-- 2. Tabel Settings
CREATE TABLE IF NOT EXISTS settings (
  id SERIAL PRIMARY KEY,
  key VARCHAR(50) UNIQUE NOT NULL,
  value VARCHAR(255) NOT NULL
);

-- 3. Tabel Users
CREATE TABLE IF NOT EXISTS users (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  role user_role NOT NULL DEFAULT 'warga',
  username VARCHAR(50) UNIQUE NOT NULL,
  password VARCHAR(100) NOT NULL,
  no_wa VARCHAR(20) DEFAULT NULL,
  address TEXT DEFAULT NULL,
  latitude NUMERIC(10,8) DEFAULT NULL,
  longitude NUMERIC(11,8) DEFAULT NULL
);

-- 4. Tabel Houses
CREATE TABLE IF NOT EXISTS houses (
  id SERIAL PRIMARY KEY,
  user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  house_number VARCHAR(20) NOT NULL,
  last_meter NUMERIC(10,2) DEFAULT 0.00
);

-- 5. Tabel Bills
CREATE TABLE IF NOT EXISTS bills (
  id SERIAL PRIMARY KEY,
  house_id INT NOT NULL REFERENCES houses(id) ON DELETE CASCADE,
  period_month INT NOT NULL,
  period_year INT NOT NULL,
  prev_meter NUMERIC(10,2) DEFAULT 0.00,
  curr_meter NUMERIC(10,2) DEFAULT 0.00,
  usage_m3 NUMERIC(10,2) DEFAULT 0.00,
  total_amount NUMERIC(12,2) DEFAULT 0.00,
  status bill_status DEFAULT 'belum'
);

-- 6. Tabel Tariffs
CREATE TABLE IF NOT EXISTS tariffs (
  id SERIAL PRIMARY KEY,
  min_m3 NUMERIC(10,2) NOT NULL,
  max_m3 NUMERIC(10,2) DEFAULT NULL,
  price_per_m3 NUMERIC(12,2) NOT NULL
);

-- 7. Tabel Payments
CREATE TABLE IF NOT EXISTS payments (
  id SERIAL PRIMARY KEY,
  bill_id INT NOT NULL REFERENCES bills(id) ON DELETE CASCADE,
  house_id INT NOT NULL REFERENCES houses(id) ON DELETE CASCADE,
  payment_method payment_method NOT NULL,
  status payment_status DEFAULT 'pending',
  photo_path VARCHAR(500) DEFAULT NULL,
  verified_by INT DEFAULT NULL REFERENCES users(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- SEEDER: Data Awal
-- ============================================================

-- Admin default (password: admin123)
INSERT INTO users (name, role, username, password, no_wa, address)
VALUES ('Admin Utama', 'admin', 'admin', 'admin123', '08123456789', 'Kantor PDAM');

-- Contoh warga (password: warga123)
INSERT INTO users (name, role, username, password, no_wa, address)
VALUES ('Budi Santoso', 'warga', 'budi', 'warga123', '085712345678', 'Jl. Merdeka No. 1'),
       ('Siti Rahmawati', 'warga', 'siti', 'warga123', '087812345679', 'Jl. Merdeka No. 2');

-- Contoh rumah
INSERT INTO houses (user_id, house_number, last_meter)
VALUES (2, 'RT01-RW01-001', 45.00),
       (3, 'RT01-RW01-002', 30.00);

-- Contoh tagihan
INSERT INTO bills (house_id, period_month, period_year, prev_meter, curr_meter, usage_m3, total_amount, status)
VALUES (1, 5, 2026, 45.00, 57.00, 12.00, 31000.00, 'lunas'),
       (1, 4, 2026, 35.00, 45.00, 10.00, 25000.00, 'lunas'),
       (1, 3, 2026, 27.00, 35.00, 8.00, 16000.00, 'lunas'),
       (1, 2, 2026, 18.00, 27.00, 9.00, 18000.00, 'lunas'),
       (1, 1, 2026, 11.00, 18.00, 7.00, 14000.00, 'lunas'),
       (1, 12, 2025, 0.00, 11.00, 11.00, 28000.00, 'lunas'),
       (2, 5, 2026, 30.00, 38.00, 8.00, 16000.00, 'belum'),
       (2, 4, 2026, 24.00, 30.00, 6.00, 12000.00, 'lunas');

-- Default tarif progresif
INSERT INTO tariffs (min_m3, max_m3, price_per_m3) VALUES
  (0, 10, 2000),
  (10, NULL, 3000);

-- Default settings
INSERT INTO settings (key, value) VALUES
  ('admin_phone', '08123456789'),
  ('teknisi_phone', '081987654321')
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;

-- ============================================================
-- SUPABASE STORAGE: Buat bucket untuk bukti pembayaran
-- (Jalankan via Supabase Dashboard > Storage)
-- Nama bucket: payment-photos
-- Public bucket (bisa diakses tanpa auth)
-- ============================================================
