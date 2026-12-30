<?php

declare(strict_types=1);

require_once __DIR__ . '/helpers/auth.php';

requireRole(requireAuth($pdo), ['owner', 'staff']);
if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    methodNotAllowed(['GET']);
}
$stmt = $pdo->query(
    'SELECT id, nama, satuan, harga_reguler, harga_express FROM layanan WHERE aktif = 1 ORDER BY nama'
);
response(true, 'Tarif untuk transaksi', $stmt->fetchAll());
