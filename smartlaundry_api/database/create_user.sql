-- Jalankan sekali pada instalasi baru dan simpan sandi yang dihasilkan.
CREATE USER 'smartlaundry_app'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
GRANT SELECT, INSERT, UPDATE, DELETE ON smart_laundry.* TO 'smartlaundry_app'@'localhost';
