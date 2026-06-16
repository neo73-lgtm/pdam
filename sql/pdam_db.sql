-- ============================================================
-- DATABASE PDAM Skala Dusun/Kelurahan
-- ============================================================

CREATE DATABASE IF NOT EXISTS pdam_db;
USE pdam_db;

-- -----------------------------------------------------------
-- Tabel Settings (konfigurasi global)
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS settings (
  id INT AUTO_INCREMENT PRIMARY KEY,
  `key` VARCHAR(50) UNIQUE NOT NULL,
  `value` VARCHAR(255) NOT NULL
) ENGINE=InnoDB;

-- -----------------------------------------------------------
-- Tabel Users (dengan field tambahan)
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  role ENUM('admin', 'warga') NOT NULL DEFAULT 'warga',
  username VARCHAR(50) UNIQUE NOT NULL,
  password VARCHAR(100) NOT NULL,
  no_wa VARCHAR(20) DEFAULT NULL,
  address TEXT DEFAULT NULL,
  latitude DECIMAL(10,8) DEFAULT NULL,
  longitude DECIMAL(11,8) DEFAULT NULL
) ENGINE=InnoDB;

-- -----------------------------------------------------------
-- Tabel Houses (Rumah / Sambungan PDAM)
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS houses (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  house_number VARCHAR(20) NOT NULL,
  last_meter DECIMAL(10,2) DEFAULT 0.00,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------------
-- Tabel Bills (Tagihan)
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS bills (
  id INT AUTO_INCREMENT PRIMARY KEY,
  house_id INT NOT NULL,
  period_month INT NOT NULL,
  period_year INT NOT NULL,
  prev_meter DECIMAL(10,2) DEFAULT 0.00,
  curr_meter DECIMAL(10,2) DEFAULT 0.00,
  usage_m3 DECIMAL(10,2) DEFAULT 0.00,
  total_amount DECIMAL(12,2) DEFAULT 0.00,
  status ENUM('lunas', 'belum', 'pending') DEFAULT 'belum',
  FOREIGN KEY (house_id) REFERENCES houses(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------------
-- Tabel Tariffs (Tarif progresif per m3)
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS tariffs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  min_m3 DECIMAL(10,2) NOT NULL,
  max_m3 DECIMAL(10,2) DEFAULT NULL COMMENT 'NULL = unlimited',
  price_per_m3 DECIMAL(12,2) NOT NULL
) ENGINE=InnoDB;

-- -----------------------------------------------------------
-- Tabel Payments (Riwayat pembayaran)
-- -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS payments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  bill_id INT NOT NULL,
  house_id INT NOT NULL,
  payment_method ENUM('qris', 'tunai') NOT NULL,
  status ENUM('pending', 'verified', 'rejected') DEFAULT 'pending',
  photo_path VARCHAR(500) DEFAULT NULL,
  verified_by INT DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (bill_id) REFERENCES bills(id) ON DELETE CASCADE,
  FOREIGN KEY (house_id) REFERENCES houses(id) ON DELETE CASCADE,
  FOREIGN KEY (verified_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- -----------------------------------------------------------
-- Data Awal (Seeder)
-- -----------------------------------------------------------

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

-- Contoh tagihan bulan lalu (prev_meter = meter sebelumnya, curr_meter = meter sesudah)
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

-- Default settings (nomor admin & teknisi)
INSERT INTO settings (`key`, `value`) VALUES
  ('admin_phone', '08123456789'),
  ('teknisi_phone', '081987654321')
ON DUPLICATE KEY UPDATE `value` = VALUES(`value`);
