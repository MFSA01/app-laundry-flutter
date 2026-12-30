<?php

declare(strict_types=1);

require_once __DIR__ . '/../helpers/auth.php';

$user = requireAuth($pdo);
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    methodNotAllowed(['POST']);
}
$data = getBody();
$current = $data['current_password'] ?? null;
$pdo->beginTransaction();
$stmt = $pdo->prepare('SELECT password FROM users WHERE id = ? FOR UPDATE');
$stmt->execute([$user['id']]);
if (!is_string($current) || strlen($current) > 72 || !password_verify($current, $stmt->fetchColumn())) {
    throw new ApiException(422, 'Kata sandi lama salah');
}
$hash = newPasswordHash($data['new_password'] ?? null);
$pdo->prepare('UPDATE users SET password = ? WHERE id = ?')->execute([$hash, $user['id']]);
$pdo->prepare('DELETE FROM user_tokens WHERE user_id = ?')->execute([$user['id']]);
$pdo->commit();
response(true, 'Kata sandi diubah. Silakan masuk kembali.');
