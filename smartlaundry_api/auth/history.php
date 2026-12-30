<?php

declare(strict_types=1);

require_once __DIR__ . '/../helpers/auth.php';

$user = requireAuth($pdo);
if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    methodNotAllowed(['GET']);
}
$stmt = $pdo->prepare('SELECT created_at, success, ip FROM login_history WHERE user_id = ? ORDER BY id DESC LIMIT 20');
$stmt->execute([$user['id']]);
response(true, 'Riwayat login', $stmt->fetchAll());
