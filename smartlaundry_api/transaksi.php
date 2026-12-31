<?php

declare(strict_types=1);

require_once __DIR__ . '/helpers/auth.php';
$user = requireAuth($pdo);
requireRole($user, ['owner', 'staff']);

$method = $_SERVER['REQUEST_METHOD'] ?? 'GET';

function invoice(int|string $id): string
{
    return 'INV-' . str_pad((string) $id, 6, '0', STR_PAD_LEFT);
}

function getStatusBayar(int $total, int $dibayar): string
{
    if ($dibayar >= $total) {
        return 'Lunas';
    }

    if ($dibayar === 0) {
        return 'Belum Bayar';
    }

    return 'DP';
}

if ($method === 'POST') {
    $data = getBody();

    $requestId = $data['request_id'] ?? '';
    $pelangganId = $data['pelanggan_id'] ?? '';
    $items = $data['items'] ?? [];
    $estimasi = $data['estimasi_selesai'] ?? '';
    $catatan = $data['catatan'] ?? null;
    $diskon = filter_var($data['diskon'] ?? 0, FILTER_VALIDATE_INT);

    if (
        !is_string($requestId) ||
        trim($requestId) === '' ||
        strlen($requestId) > 64 ||
        !is_string($pelangganId) ||
        trim($pelangganId) === '' ||
        !is_array($items) ||
        empty($items) ||
        count($items) > 100 ||
        !is_string($estimasi) ||
        ($catatan !== null && !is_string($catatan)) ||
        $diskon === false ||
        $diskon < 0
    ) {
        throw new ApiException(422, 'Data transaksi tidak valid');
    }

    $requestId = trim($requestId);
    $pelangganId = trim($pelangganId);
    $catatan = $catatan === null ? null : trim($catatan);
    if ($catatan === '') {
        $catatan = null;
    }

    $waktu = DateTime::createFromFormat('!Y-m-d H:i:s', $estimasi);
    if (
        !$waktu ||
        $waktu->format('Y-m-d H:i:s') !== $estimasi ||
        $waktu < new DateTime()
    ) {
        throw new ApiException(422, 'Estimasi selesai tidak valid');
    }

    $stmt = $pdo->prepare('SELECT id FROM transaksi WHERE request_id = ?');
    $stmt->execute([$requestId]);
    if ($stmt->fetch()) {
        throw new ApiException(409, 'Request transaksi sudah pernah diproses');
    }

    try {
        $pdo->beginTransaction();

        $stmt = $pdo->prepare('SELECT id, nama FROM pelanggan WHERE id = ?');
        $stmt->execute([$pelangganId]);
        $pelanggan = $stmt->fetch();
        if (!$pelanggan) {
            throw new ApiException(422, 'Pelanggan tidak ditemukan');
        }

        $subtotal = 0;
        $detail = [];

        foreach ($items as $item) {
            if (!is_array($item)) {
                throw new ApiException(422, 'Item laundry tidak valid');
            }

            $layananId = $item['layanan_id'] ?? '';
            $durasi = $item['durasi'] ?? '';
            $jumlah = filter_var($item['jumlah'] ?? null, FILTER_VALIDATE_FLOAT);
            $catatanItem = $item['catatan'] ?? null;

            if (
                !is_string($layananId) ||
                trim($layananId) === '' ||
                !in_array($durasi, ['Reguler', 'Express'], true) ||
                $jumlah === false ||
                !is_finite($jumlah) ||
                $jumlah <= 0 ||
                $jumlah > 10000 ||
                ($catatanItem !== null && !is_string($catatanItem))
            ) {
                throw new ApiException(422, 'Item laundry tidak valid');
            }

            $jumlah = (float) $jumlah;
            $layananId = trim($layananId);
            $catatanItem = $catatanItem === null ? null : trim($catatanItem);
            if ($catatanItem === '') {
                $catatanItem = null;
            }

            $stmt = $pdo->prepare(
                'SELECT * FROM layanan WHERE id = ? AND aktif = 1 FOR UPDATE'
            );
            $stmt->execute([$layananId]);
            $layanan = $stmt->fetch();

            if (!$layanan) {
                throw new ApiException(422, 'Layanan tidak ditemukan');
            }

            if ($layanan['satuan'] === 'pcs' && floor($jumlah) != $jumlah) {
                throw new ApiException(422, 'Jumlah pcs harus bilangan bulat');
            }

            if ($layanan['satuan'] === 'kg' && fmod($jumlah * 2, 1) != 0) {
                throw new ApiException(422, 'Berat harus kelipatan 0,5 kg');
            }

            $harga = $durasi === 'Express'
                ? (int) $layanan['harga_express']
                : (int) $layanan['harga_reguler'];

            $hargaClient = filter_var($item['harga'] ?? null, FILTER_VALIDATE_INT);
            if ($hargaClient !== $harga) {
                throw new ApiException(409, 'Tarif layanan berubah. Perbarui item transaksi.');
            }

            $subtotalItem = (int) round($jumlah * $harga);
            $subtotal += $subtotalItem;

            $detail[] = [
                'layanan_id' => $layananId,
                'nama_layanan' => $layanan['nama'],
                'satuan' => $layanan['satuan'],
                'durasi' => $durasi,
                'jumlah' => $jumlah,
                'harga' => $harga,
                'subtotal' => $subtotalItem,
                'catatan' => $catatanItem,
            ];
        }

        if ($diskon > $subtotal) {
            throw new ApiException(422, 'Diskon melebihi subtotal');
        }

        $total = $subtotal - $diskon;
        $bayar = $data['pembayaran'] ?? [];
        if (!is_array($bayar)) {
            throw new ApiException(422, 'Data pembayaran tidak valid');
        }

        $jenis = $bayar['jenis'] ?? '';
        $metode = $bayar['metode'] ?? null;
        $nominal = filter_var($bayar['nominal'] ?? null, FILTER_VALIDATE_INT);

        if ($nominal === false || $nominal < 0 || $nominal > $total) {
            throw new ApiException(422, 'Nominal pembayaran tidak valid');
        }

        $valid = match ($jenis) {
            'Lunas' => $nominal === $total,
            'DP' => $nominal > 0 && $nominal < $total,
            'Bayar Nanti' => $nominal === 0 && $total > 0,
            default => false,
        };

        if (!$valid) {
            throw new ApiException(422, 'Jenis pembayaran tidak sesuai');
        }

        if ($nominal > 0 && !in_array($metode, ['Tunai', 'Transfer', 'QRIS'], true)) {
            throw new ApiException(422, 'Metode pembayaran tidak valid');
        }

        $stmt = $pdo->prepare(
            'INSERT INTO transaksi
                (request_id, pelanggan_id, estimasi_selesai, subtotal, diskon, total, catatan)
             VALUES (?, ?, ?, ?, ?, ?, ?)'
        );
        $stmt->execute([$requestId, $pelangganId, $estimasi, $subtotal, $diskon, $total, $catatan]);
        $transaksiId = (int) $pdo->lastInsertId();
        $pdo->prepare('INSERT INTO transaksi_pembuat (transaksi_id, user_id) VALUES (?, ?)')
            ->execute([$transaksiId, $user['id']]);

        $stmt = $pdo->prepare(
            'INSERT INTO transaksi_detail
                (transaksi_id, layanan_id, nama_layanan, satuan, durasi, jumlah, harga, subtotal, catatan)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)'
        );
        foreach ($detail as $item) {
            $stmt->execute([
                $transaksiId,
                $item['layanan_id'],
                $item['nama_layanan'],
                $item['satuan'],
                $item['durasi'],
                $item['jumlah'],
                $item['harga'],
                $item['subtotal'],
                $item['catatan'],
            ]);
        }

        if ($nominal > 0) {
            $stmt = $pdo->prepare(
                'INSERT INTO pembayaran (transaksi_id, metode, nominal) VALUES (?, ?, ?)'
            );
            $stmt->execute([$transaksiId, $metode, $nominal]);
        }

        $statusPembayaran = getStatusBayar($total, $nominal);

        $pdo->commit();

        response(
            true,
            'Transaksi berhasil disimpan',
            [
                'id' => $transaksiId,
                'invoice' => invoice($transaksiId),
                'pelanggan_id' => $pelangganId,
                'nama_pelanggan' => $pelanggan['nama'],
                'subtotal' => $subtotal,
                'diskon' => $diskon,
                'total' => $total,
                'dibayar' => $nominal,
                'sisa' => $total - $nominal,
                'status_laundry' => 'Diterima',
                'status_pembayaran' => $statusPembayaran,
            ],
            201
        );
    } catch (Throwable $e) {
        if ($pdo->inTransaction()) {
            $pdo->rollBack();
        }

        if ($e instanceof PDOException && isDuplicateKey($e)) {
            throw new ApiException(409, 'Request transaksi sudah pernah diproses');
        }

        throw $e;
    }
}

if ($method === 'PUT') {
    $id = $_GET['id'] ?? '';
    $status = getBody()['status_laundry'] ?? null;
    if (!is_string($id) || !ctype_digit($id) || !is_string($status)) {
        throw new ApiException(422, 'ID atau status laundry tidak valid');
    }
    $next = [
        'Diterima' => ['Dicuci'],
        'Dicuci' => ['Disetrika', 'Siap Diambil'],
        'Disetrika' => ['Siap Diambil'],
        'Siap Diambil' => ['Selesai'],
        'Selesai' => [],
    ];
    $pdo->beginTransaction();
    $stmt = $pdo->prepare('SELECT status_laundry FROM transaksi WHERE id = ? FOR UPDATE');
    $stmt->execute([$id]);
    $current = $stmt->fetchColumn();
    if ($current === false) {
        throw new ApiException(404, 'Transaksi tidak ditemukan');
    }
    if (!in_array($status, $next[$current], true)) {
        throw new ApiException(409, 'Perubahan status laundry tidak diizinkan');
    }
    $pdo->prepare('UPDATE transaksi SET status_laundry = ? WHERE id = ?')
        ->execute([$status, $id]);
    $pdo->prepare('INSERT INTO riwayat_status (transaksi_id, user_id, status_awal, status_baru) VALUES (?, ?, ?, ?)')
        ->execute([$id, $user['id'], $current, $status]);
    $pdo->commit();
    response(true, 'Status laundry diperbarui');
}

if ($method === 'GET') {
    $id = $_GET['id'] ?? null;
    if ($id !== null && (!is_string($id) || $id === '')) {
        throw new ApiException(422, 'ID transaksi tidak valid');
    }

    $sql = '
        SELECT
            t.*,
            pembuat.user_id AS created_by,
            p.nama AS nama_pelanggan,
            COALESCE(b.dibayar, 0) AS dibayar
        FROM transaksi t
        LEFT JOIN transaksi_pembuat pembuat ON pembuat.transaksi_id = t.id
        JOIN pelanggan p ON p.id = t.pelanggan_id
        LEFT JOIN (
            SELECT transaksi_id, SUM(nominal) AS dibayar
            FROM pembayaran
            GROUP BY transaksi_id
        ) b ON b.transaksi_id = t.id
    ';

    if ($id !== null) {
        // Item, pembayaran, dan total dibaca dari snapshot transaksi yang sama.
        $pdo->exec('SET TRANSACTION ISOLATION LEVEL REPEATABLE READ');
        $pdo->beginTransaction();
        $sql .= ' WHERE t.id = ?';
        $stmt = $pdo->prepare($sql);
        $stmt->execute([$id]);
    } else {
        $sql .= ' ORDER BY t.id DESC';
        $stmt = $pdo->query($sql);
    }

    $data = $stmt->fetchAll();

    foreach ($data as &$item) {
        $item['invoice'] = invoice($item['id']);
        $item['sisa'] = (int) $item['total'] - (int) $item['dibayar'];
        $item['status_pembayaran'] = getStatusBayar(
            (int) $item['total'],
            (int) $item['dibayar']
        );
    }
    unset($item);

    if ($id !== null) {
        if (empty($data)) {
            throw new ApiException(404, 'Transaksi tidak ditemukan');
        }

        $hasil = $data[0];

        $stmt = $pdo->prepare('SELECT * FROM transaksi_detail WHERE transaksi_id = ?');
        $stmt->execute([$id]);
        $hasil['items'] = $stmt->fetchAll();

        $stmt = $pdo->prepare(
            'SELECT * FROM pembayaran WHERE transaksi_id = ? ORDER BY id ASC'
        );
        $stmt->execute([$id]);
        $hasil['pembayaran'] = $stmt->fetchAll();

        $stmt = $pdo->prepare(
            'SELECT r.status_awal, r.status_baru, r.created_at, u.nama
             FROM riwayat_status r JOIN users u ON u.id = r.user_id
             WHERE r.transaksi_id = ? ORDER BY r.id DESC'
        );
        $stmt->execute([$id]);
        $hasil['riwayat_status'] = $stmt->fetchAll();
        $pdo->commit();

        response(true, 'Detail transaksi berhasil diperoleh', $hasil);
    }

    response(true, 'Riwayat transaksi berhasil diperoleh', $data);
}

methodNotAllowed(['GET', 'POST', 'PUT']);
