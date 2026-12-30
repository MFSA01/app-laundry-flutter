<?php

declare(strict_types=1);

require_once __DIR__ . '/helpers/auth.php';
$user = requireAuth($pdo);
requireRole($user, ['owner']);

$method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
$id = $_GET['id'] ?? null;

if ($id !== null && !is_string($id)) {
    throw new ApiException(422, 'ID layanan tidak valid');
}

if ($method === 'GET') {
    $stmt = $pdo->query('SELECT * FROM layanan WHERE aktif = 1 ORDER BY nama ASC');
    response(true, 'Data layanan berhasil diperoleh', $stmt->fetchAll());
}

if ($method === 'POST' || $method === 'PUT') {
    $data = getBody();
    $nama = $data['nama'] ?? '';
    $satuan = $data['satuan'] ?? '';
    $reguler = filter_var($data['harga_reguler'] ?? null, FILTER_VALIDATE_INT);
    $express = filter_var($data['harga_express'] ?? null, FILTER_VALIDATE_INT);

    if (
        !is_string($nama) ||
        !is_string($satuan) ||
        trim($nama) === '' ||
        mb_strlen(trim($nama)) > 100 ||
        !in_array($satuan, ['kg', 'pcs'], true) ||
        $reguler === false ||
        $express === false ||
        $reguler <= 0 ||
        $express <= 0 ||
        $reguler > 1_000_000_000 ||
        $express > 1_000_000_000
    ) {
        throw new ApiException(422, 'Data layanan tidak valid');
    }

    $nama = trim($nama);

    if ($method === 'POST') {
        $idBaru = bin2hex(random_bytes(16));
        $stmt = $pdo->prepare(
            'INSERT INTO layanan (id, nama, satuan, harga_reguler, harga_express)
             VALUES (?, ?, ?, ?, ?)'
        );
        $stmt->execute([$idBaru, $nama, $satuan, $reguler, $express]);
        $id = $idBaru;
    } else {
        if ($id === null || $id === '') {
            throw new ApiException(422, 'ID layanan tidak valid');
        }

        $stmt = $pdo->prepare('SELECT id FROM layanan WHERE id = ? AND aktif = 1');
        $stmt->execute([$id]);
        if (!$stmt->fetch()) {
            throw new ApiException(404, 'Layanan tidak ditemukan');
        }

        $stmt = $pdo->prepare(
            'UPDATE layanan
             SET nama = ?, satuan = ?, harga_reguler = ?, harga_express = ?
             WHERE id = ?'
        );
        $stmt->execute([$nama, $satuan, $reguler, $express, $id]);
    }

    response(
        true,
        'Layanan berhasil disimpan',
        ['id' => $id],
        $method === 'POST' ? 201 : 200
    );
}

if ($method === 'DELETE') {
    if ($id === null || $id === '') {
        throw new ApiException(422, 'ID layanan tidak valid');
    }

    $stmt = $pdo->prepare('UPDATE layanan SET aktif = 0 WHERE id = ? AND aktif = 1');
    $stmt->execute([$id]);

    if ($stmt->rowCount() === 0) {
        throw new ApiException(404, 'Layanan aktif tidak ditemukan');
    }

    response(true, 'Layanan berhasil dinonaktifkan');
}

methodNotAllowed(['GET', 'POST', 'PUT', 'DELETE']);
