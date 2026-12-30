<?php

declare(strict_types=1);

require_once __DIR__ . '/helpers/auth.php';
$user = requireAuth($pdo);
requireRole($user, ['owner', 'staff']);

$method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
$id = $_GET['id'] ?? null;

if ($id !== null && !is_string($id)) {
    throw new ApiException(422, 'ID pelanggan tidak valid');
}

function validasiPelanggan(array $data): array
{
    $nama = $data['nama'] ?? '';
    $nomor = $data['nomor_whatsapp'] ?? '';
    $alamat = $data['alamat'] ?? '';

    if (!is_string($nama) || !is_string($nomor) || ($alamat !== null && !is_string($alamat))) {
        throw new ApiException(422, 'Data pelanggan tidak valid');
    }

    $nama = trim($nama);
    $nomor = trim($nomor);
    $alamat = trim((string) $alamat);

    if (mb_strlen($nama) < 3 || mb_strlen($nama) > 100) {
        throw new ApiException(422, 'Nama harus terdiri dari 3-100 karakter');
    }

    if (!preg_match('/^\d{10,15}$/', $nomor)) {
        throw new ApiException(422, 'Nomor WhatsApp harus 10-15 digit');
    }

    if (mb_strlen($alamat) > 500) {
        throw new ApiException(422, 'Alamat maksimal 500 karakter');
    }

    return [
        $nama,
        $nomor,
        $alamat === '' ? null : $alamat,
    ];
}

if ($method === 'GET') {
    if ($id !== null) {
        $stmt = $pdo->prepare('SELECT * FROM pelanggan WHERE id = ?');
        $stmt->execute([$id]);
        $data = $stmt->fetch();

        if (!$data) {
            response(false, 'Pelanggan tidak ditemukan', null, 404);
        }
    } else {
        $stmt = $pdo->query('SELECT * FROM pelanggan ORDER BY nama ASC');
        $data = $stmt->fetchAll();
    }

    response(true, 'Data pelanggan berhasil diperoleh', $data);
}

if ($method === 'POST') {
    [$nama, $nomor, $alamat] = validasiPelanggan(getBody());
    $idBaru = bin2hex(random_bytes(16));

    try {
        $stmt = $pdo->prepare(
            'INSERT INTO pelanggan (id, nama, nomor_whatsapp, alamat) VALUES (?, ?, ?, ?)'
        );
        $stmt->execute([$idBaru, $nama, $nomor, $alamat]);
    } catch (PDOException $e) {
        if (isDuplicateKey($e)) {
            throw new ApiException(409, 'Nomor WhatsApp sudah terdaftar');
        }
        throw $e;
    }

    response(
        true,
        'Pelanggan berhasil ditambahkan',
        [
            'id' => $idBaru,
            'nama' => $nama,
            'nomor_whatsapp' => $nomor,
            'alamat' => $alamat,
        ],
        201
    );
}

if ($method === 'PUT') {
    if ($id === null || $id === '' || $id === 'UMUM') {
        throw new ApiException(422, 'ID pelanggan tidak valid');
    }

    $stmt = $pdo->prepare('SELECT id FROM pelanggan WHERE id = ?');
    $stmt->execute([$id]);
    if (!$stmt->fetch()) {
        throw new ApiException(404, 'Pelanggan tidak ditemukan');
    }

    [$nama, $nomor, $alamat] = validasiPelanggan(getBody());

    try {
        $stmt = $pdo->prepare(
            'UPDATE pelanggan SET nama = ?, nomor_whatsapp = ?, alamat = ? WHERE id = ?'
        );
        $stmt->execute([$nama, $nomor, $alamat, $id]);
    } catch (PDOException $e) {
        if (isDuplicateKey($e)) {
            throw new ApiException(409, 'Nomor WhatsApp sudah terdaftar');
        }
        throw $e;
    }

    response(
        true,
        'Pelanggan berhasil diperbarui',
        [
            'id' => $id,
            'nama' => $nama,
            'nomor_whatsapp' => $nomor,
            'alamat' => $alamat,
        ]
    );
}

if ($method === 'DELETE') {
    if ($id === null || $id === '' || $id === 'UMUM') {
        throw new ApiException(422, 'Pelanggan tidak dapat dihapus');
    }

    try {
        $stmt = $pdo->prepare('DELETE FROM pelanggan WHERE id = ?');
        $stmt->execute([$id]);
    } catch (PDOException $e) {
        if (isDuplicateKey($e)) {
            throw new ApiException(409, 'Pelanggan masih memiliki riwayat transaksi');
        }
        throw $e;
    }

    if ($stmt->rowCount() === 0) {
        throw new ApiException(404, 'Pelanggan tidak ditemukan');
    }

    response(true, 'Pelanggan berhasil dihapus');
}

methodNotAllowed(['GET', 'POST', 'PUT', 'DELETE']);
