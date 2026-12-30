<?php

declare(strict_types=1);

require_once __DIR__ . '/../helpers/auth.php';

$user = requireAuth($pdo);
if ($_SERVER['REQUEST_METHOD'] === 'PUT') {
    $data = getBody();
    $user['nama'] = validText($data['nama'] ?? null);
    $user['cabang'] = validText($data['cabang'] ?? null);
    $phone = $data['telepon'] ?? null;
    if (!is_string($phone) || !preg_match('/^\d{10,15}$/D', $phone)) {
        throw new ApiException(422, 'Nomor telepon harus 10 sampai 15 digit');
    }
    $user['telepon'] = $phone;
    $pdo->prepare('UPDATE users SET nama = ?, telepon = ?, cabang = ? WHERE id = ?')
        ->execute([$user['nama'], $phone, $user['cabang'], $user['id']]);
} elseif ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    methodNotAllowed(['GET', 'PUT']);
}
response(true, 'Profil pengguna', profile($user));
