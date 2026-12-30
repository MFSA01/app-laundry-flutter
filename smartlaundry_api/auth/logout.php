<?php

declare(strict_types=1);

require_once __DIR__ . '/../helpers/auth.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    methodNotAllowed(['POST']);
}
$user = requireAuth($pdo);
if ((getBody()['all'] ?? false) === true) {
    $pdo->prepare('DELETE FROM user_tokens WHERE user_id = ?')->execute([$user['id']]);
} else {
    $pdo->prepare('DELETE FROM user_tokens WHERE id = ?')->execute([$user['token_id']]);
}
response(true, 'Logout berhasil');
