-- ============================================================
-- MIGRASI: Tambah kolom baru ke tabel users
-- Jalankan jika database sudah ada sebelumnya
-- ============================================================

USE pdam_db;

-- Tambah kolom ke tabel users (jika belum ada)
ALTER TABLE users
  ADD COLUMN IF NOT EXISTS no_wa VARCHAR(20) DEFAULT NULL AFTER password,
  ADD COLUMN IF NOT EXISTS address TEXT DEFAULT NULL AFTER no_wa,
  ADD COLUMN IF NOT EXISTS latitude DECIMAL(10,8) DEFAULT NULL AFTER address,
  ADD COLUMN IF NOT EXISTS longitude DECIMAL(11,8) DEFAULT NULL AFTER latitude;

-- Buat tabel settings (jika belum ada)
CREATE TABLE IF NOT EXISTS settings (
  id INT AUTO_INCREMENT PRIMARY KEY,
  `key` VARCHAR(50) UNIQUE NOT NULL,
  `value` VARCHAR(255) NOT NULL
) ENGINE=InnoDB;

-- Insert default settings
INSERT INTO settings (`key`, `value`) VALUES
  ('admin_phone', '08123456789'),
  ('teknisi_phone', '081987654321')
ON DUPLICATE KEY UPDATE `value` = VALUES(`value`);
