<?php

declare(strict_types=1);

if (PHP_SAPI !== 'cli') {
    http_response_code(403);
    exit;
}

require_once __DIR__ . '/../config/database.php';

// Hanya untuk praktikum lokal. Menjalankan ulang tidak mereset akun.
$insert = $pdo->prepare(
    'INSERT INTO users (nama, email, password, role) VALUES (?, ?, ?, ?)
     ON DUPLICATE KEY UPDATE id = id'
);
foreach ([
    ['Owner Laundry', 'owner@laundry.com', 'Owner123!', 'owner'],
    ['Siti Amelia', 'staff@laundry.com', 'Staff123!', 'staff'],
] as [$nama, $email, $plain, $role]) {
    $insert->execute([$nama, $email, password_hash($plain, PASSWORD_DEFAULT), $role]);
    echo $email . ($insert->rowCount() ? ' dibuat' : ' sudah ada') . PHP_EOL;
}
