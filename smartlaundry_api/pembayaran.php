<?php

declare(strict_types=1);

require_once __DIR__ . '/helpers/auth.php';
$user = requireAuth($pdo);
requireRole($user, ['owner', 'staff']);

if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST') {
    methodNotAllowed(['POST']);
}

$data = getBody();
$id = $data['transaksi_id'] ?? null;
$metode = $data['metode'] ?? '';
$nominal = filter_var($data['nominal'] ?? null, FILTER_VALIDATE_INT);

if (
    (!is_string($id) && !is_int($id)) ||
    (string) $id === '' ||
    $nominal === false ||
    $nominal <= 0 ||
    !in_array($metode, ['Tunai', 'Transfer', 'QRIS'], true)
) {
    throw new ApiException(422, 'Data pembayaran tidak valid');
}

try {
    $pdo->beginTransaction();

    $stmt = $pdo->prepare('SELECT id, total FROM transaksi WHERE id = ? FOR UPDATE');
    $stmt->execute([$id]);
    $transaksi = $stmt->fetch();

    if (!$transaksi) {
        throw new ApiException(404, 'Transaksi tidak ditemukan');
    }

    $stmt = $pdo->prepare(
        'SELECT COALESCE(SUM(nominal), 0) FROM pembayaran WHERE transaksi_id = ?'
    );
    $stmt->execute([$transaksi['id']]);
    $dibayar = (int) $stmt->fetchColumn();

    $sisa = (int) $transaksi['total'] - $dibayar;
    if ($nominal > $sisa) {
        throw new ApiException(422, 'Pembayaran melebihi sisa tagihan');
    }

    $stmt = $pdo->prepare(
        'INSERT INTO pembayaran (transaksi_id, metode, nominal) VALUES (?, ?, ?)'
    );
    $stmt->execute([$transaksi['id'], $metode, $nominal]);

    $dibayarBaru = $dibayar + $nominal;
    $sisaBaru = $sisa - $nominal;
    $statusPembayaran = $sisaBaru === 0 ? 'Lunas' : 'DP';

    $pdo->commit();

    response(
        true,
        'Pembayaran berhasil disimpan',
        [
            'transaksi_id' => $transaksi['id'],
            'dibayar' => $dibayarBaru,
            'sisa' => $sisaBaru,
            'status_pembayaran' => $statusPembayaran,
        ],
        201
    );
} catch (Throwable $e) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }

    throw $e;
}
