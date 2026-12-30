<?php

declare(strict_types=1);

require_once __DIR__ . '/../helpers/auth.php';

requireRole(requireAuth($pdo), ['owner']);
if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    methodNotAllowed(['GET']);
}
$report = $pdo->query(
    'SELECT COUNT(*) AS transaksi, COALESCE(SUM(total), 0) AS tagihan,
     (SELECT COALESCE(SUM(nominal), 0) FROM pembayaran) AS pemasukan FROM transaksi'
)->fetch();
$report = array_map('intval', $report);
$report['piutang'] = $report['tagihan'] - $report['pemasukan'];
response(true, 'Laporan keuangan seluruh periode', $report);
