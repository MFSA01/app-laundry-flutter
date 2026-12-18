-- Membuat user aplikasi SmartLaundry.
-- Jalankan sebagai root: mysql -u root < database/create_user.sql

CREATE USER IF NOT EXISTS 'smartlaundry_app'@'localhost' IDENTIFIED BY 'admin';
ALTER USER 'smartlaundry_app'@'localhost' IDENTIFIED BY 'admin';

CREATE USER IF NOT EXISTS 'smartlaundry_app'@'127.0.0.1' IDENTIFIED BY 'admin';
ALTER USER 'smartlaundry_app'@'127.0.0.1' IDENTIFIED BY 'admin';

GRANT SELECT, INSERT, UPDATE, DELETE ON smart_laundry.* TO 'smartlaundry_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON smart_laundry.* TO 'smartlaundry_app'@'127.0.0.1';

FLUSH PRIVILEGES;
