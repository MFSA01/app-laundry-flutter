<?php

declare(strict_types=1);

// Router untuk php -S. File SQL, konfigurasi, skrip CLI, dan dokumentasi
// berada di folder yang sama tetapi tidak perlu disajikan melalui HTTP.
$path = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);
if (is_string($path) && preg_match(
    '~^/(?:auth/(?:login|me|logout|history|password)|laporan/keuangan|pelanggan|layanan|katalog|transaksi|pembayaran|users)\.php$~D',
    $path
)) {
    require __DIR__ . $path;
    exit;
}
require_once __DIR__ . '/helpers/response.php';
response(false, 'Endpoint tidak ditemukan', null, 404);
