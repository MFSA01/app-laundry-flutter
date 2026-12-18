-- Latihan 1 Modul 12 - CRUD pelanggan di MySQL.
-- Jalankan: mysql -u root smart_laundry < database/latihan_1_pelanggan.sql

USE smart_laundry;

-- Bersihkan data latihan bila skrip dijalankan ulang.
DELETE FROM pelanggan WHERE id = 'LATIHAN-01';

-- 1. INSERT satu pelanggan latihan.
INSERT INTO pelanggan (id, nama, nomor_whatsapp, alamat)
VALUES ('LATIHAN-01', 'Andi Pratama', '089900000001', 'Jl. Latihan No. 1');

-- 2. SELECT seluruh pelanggan, diurutkan berdasarkan nama.
SELECT id, nama, nomor_whatsapp, alamat
FROM pelanggan
ORDER BY nama ASC;

-- 3. Pencarian pelanggan berdasarkan nama.
SELECT id, nama, nomor_whatsapp, alamat
FROM pelanggan
WHERE nama LIKE '%Andi%';

-- 4. UPDATE alamat pelanggan latihan.
UPDATE pelanggan
SET alamat = 'Jl. Latihan No. 2'
WHERE id = 'LATIHAN-01';

SELECT id, nama, alamat
FROM pelanggan
WHERE id = 'LATIHAN-01';

-- 5. COUNT jumlah pelanggan.
SELECT COUNT(*) AS jumlah_pelanggan
FROM pelanggan;

-- 6. DELETE pelanggan latihan.
DELETE FROM pelanggan
WHERE id = 'LATIHAN-01';

-- 7. Pastikan data latihan sudah terhapus.
SELECT COUNT(*) AS sisa_pelanggan_latihan
FROM pelanggan
WHERE id = 'LATIHAN-01';
