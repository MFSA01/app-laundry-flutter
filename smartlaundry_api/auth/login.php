<?php

declare(strict_types=1);

require_once __DIR__ . '/../helpers/auth.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    methodNotAllowed(['POST']);
}
$data = getBody();
$email = validEmail($data['email'] ?? null);
$password = $data['password'] ?? null;
if (!is_string($password) || $password === '' || strlen($password) > 72 || str_contains($password, "\0")) {
    throw new ApiException(422, 'Kata sandi tidak valid');
}

$ip = $_SERVER['REMOTE_ADDR'] ?? '';
$pdo->beginTransaction();
$stmt = $pdo->prepare('SELECT * FROM users WHERE email = ? FOR UPDATE');
$stmt->execute([$email]);
$user = $stmt->fetch();

$attempts = $pdo->prepare(
    'SELECT COUNT(*) FROM login_history WHERE email = ? AND ip = ?
     AND success = 0 AND created_at > NOW() - INTERVAL 5 MINUTE'
);
$attempts->execute([$email, $ip]);
if ($attempts->fetchColumn() >= 5) {
    throw new ApiException(429, 'Terlalu banyak percobaan. Coba kembali dalam 5 menit.');
}

$ok = $user && password_verify($password, $user['password']) && $user['is_active'];
$pdo->prepare('INSERT INTO login_history (user_id, email, ip, success) VALUES (?, ?, ?, ?)')
    ->execute([$user['id'] ?? null, $email, $ip, (int) $ok]);
if (!$ok) {
    $pdo->commit();
    throw new ApiException(401, 'Email atau kata sandi salah.');
}

$token = bin2hex(random_bytes(32));
$pdo->prepare('DELETE FROM user_tokens WHERE user_id = ? AND expires_at <= UTC_TIMESTAMP()')
    ->execute([$user['id']]);
$pdo->prepare(
    'INSERT INTO user_tokens (user_id, token_hash, expires_at)
     VALUES (?, ?, UTC_TIMESTAMP() + INTERVAL 24 HOUR)'
)->execute([$user['id'], hash('sha256', $token)]);
$pdo->commit();

response(true, 'Login berhasil', [
    'token' => $token,
    'token_type' => 'Bearer',
    'expires_in' => 86400,
    'user' => profile($user),
]);
