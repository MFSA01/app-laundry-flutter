-- SmartLaundry Modul 12 - skema database MySQL
-- Jalankan sebagai root: mysql -u root < database/schema.sql
-- Lalu buat user aplikasi dengan: mysql -u root < database/create_user.sql

CREATE DATABASE IF NOT EXISTS smart_laundry
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE smart_laundry;

CREATE TABLE IF NOT EXISTS pelanggan (
  id VARCHAR(40) PRIMARY KEY,
  nama VARCHAR(100) NOT NULL,
  nomor_whatsapp VARCHAR(15) NULL,
  alamat TEXT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uk_whatsapp (nomor_whatsapp)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS layanan (
  id VARCHAR(40) PRIMARY KEY,
  nama VARCHAR(100) NOT NULL,
  satuan ENUM('kg', 'pcs') NOT NULL,
  harga_reguler INT UNSIGNED NOT NULL,
  harga_express INT UNSIGNED NOT NULL,
  aktif TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS transaksi (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  request_id VARCHAR(64) NOT NULL UNIQUE,
  pelanggan_id VARCHAR(40) NOT NULL,
  tanggal_masuk DATETIME DEFAULT CURRENT_TIMESTAMP,
  estimasi_selesai DATETIME NOT NULL,
  subtotal BIGINT UNSIGNED NOT NULL,
  diskon BIGINT UNSIGNED NOT NULL DEFAULT 0,
  total BIGINT UNSIGNED NOT NULL,
  catatan TEXT NULL,
  status_laundry ENUM(
    'Diterima',
    'Dicuci',
    'Disetrika',
    'Siap Diambil',
    'Selesai'
  ) NOT NULL DEFAULT 'Diterima',
  CONSTRAINT fk_transaksi_pelanggan
    FOREIGN KEY (pelanggan_id) REFERENCES pelanggan(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS transaksi_detail (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  transaksi_id BIGINT UNSIGNED NOT NULL,
  layanan_id VARCHAR(40) NOT NULL,
  nama_layanan VARCHAR(100) NOT NULL,
  satuan ENUM('kg', 'pcs') NOT NULL,
  durasi ENUM('Reguler', 'Express') NOT NULL,
  jumlah DECIMAL(10, 2) NOT NULL,
  harga INT UNSIGNED NOT NULL,
  subtotal BIGINT UNSIGNED NOT NULL,
  catatan TEXT NULL,
  CONSTRAINT fk_detail_transaksi
    FOREIGN KEY (transaksi_id) REFERENCES transaksi(id) ON DELETE RESTRICT,
  CONSTRAINT fk_detail_layanan
    FOREIGN KEY (layanan_id) REFERENCES layanan(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS pembayaran (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  transaksi_id BIGINT UNSIGNED NOT NULL,
  tanggal_bayar DATETIME DEFAULT CURRENT_TIMESTAMP,
  metode ENUM('Tunai', 'Transfer', 'QRIS') NOT NULL,
  nominal BIGINT UNSIGNED NOT NULL,
  CONSTRAINT fk_pembayaran_transaksi
    FOREIGN KEY (transaksi_id) REFERENCES transaksi(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Master data awal Modul 12 (tanpa transaksi contoh).
INSERT IGNORE INTO pelanggan (id, nama, nomor_whatsapp, alamat) VALUES
  ('P001', 'Nadia Putri', '081200001234', 'Jl. Melati No. 10'),
  ('P002', 'Budi Santoso', '081322224567', NULL),
  ('P003', 'Siti Amelia', '081377778888', 'Jl. Mawar No. 5'),
  ('UMUM', 'Pelanggan Umum', NULL, NULL);

INSERT IGNORE INTO layanan
  (id, nama, satuan, harga_reguler, harga_express) VALUES
  ('L001', 'Cuci Setrika', 'kg', 8000, 12000),
  ('L002', 'Cuci Kering', 'kg', 6000, 9000),
  ('L003', 'Setrika Saja', 'kg', 5000, 8000),
  ('L004', 'Bedcover', 'pcs', 25000, 35000);
