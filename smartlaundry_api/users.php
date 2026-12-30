<?php

declare(strict_types=1);

require_once __DIR__ . '/helpers/auth.php';

$user = requireAuth($pdo);
requireRole($user, ['owner']);
$method = $_SERVER['REQUEST_METHOD'];
if ($method === 'GET') {
    $rows = $pdo->query('SELECT id, nama, email, role, is_active FROM users ORDER BY nama');
    response(true, 'Daftar pengguna', $rows->fetchAll());
}
if ($method === 'POST') {
    $data = getBody();
    $nama = validText($data['nama'] ?? null);
    $email = validEmail($data['email'] ?? null);
    $hash = newPasswordHash($data['password'] ?? null);
    $role = $data['role'] ?? 'staff';
    if (!in_array($role, ['owner', 'staff'], true)) {
        throw new ApiException(422, 'Peran tidak valid');
    }
    $pdo->prepare('INSERT INTO users (nama, email, password, role) VALUES (?, ?, ?, ?)')
        ->execute([$nama, $email, $hash, $role]);
    response(true, 'Akun dibuat', ['id' => (int) $pdo->lastInsertId()], 201);
}
if ($method === 'PUT') {
    $data = getBody();
    $id = $data['id'] ?? null;
    $active = $data['is_active'] ?? null;
    if (!is_int($id) || !is_bool($active) || $id === (int) $user['id']) {
        throw new ApiException(422, 'Pilih akun lain dan tentukan statusnya');
    }
    $pdo->beginTransaction();
    $stmt = $pdo->prepare('SELECT id FROM users WHERE id = ? FOR UPDATE');
    $stmt->execute([$id]);
    if (!$stmt->fetch()) {
        throw new ApiException(404, 'Akun tidak ditemukan');
    }
    $pdo->prepare('UPDATE users SET is_active = ? WHERE id = ?')->execute([(int) $active, $id]);
    if (!$active) {
        $pdo->prepare('DELETE FROM user_tokens WHERE user_id = ?')->execute([$id]);
    }
    $pdo->commit();
    response(true, 'Status akun diperbarui');
}
methodNotAllowed(['GET', 'POST', 'PUT']);
