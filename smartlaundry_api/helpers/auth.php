<?php

declare(strict_types=1);

require_once __DIR__ . '/response.php';
require_once __DIR__ . '/../config/database.php';

function requireAuth(PDO $pdo): array
{
    $header = $_SERVER['HTTP_AUTHORIZATION'] ?? $_SERVER['REDIRECT_HTTP_AUTHORIZATION'] ?? '';
    if (!preg_match('/^Bearer ([a-f0-9]{64})$/iD', $header, $match)) {
        throw new ApiException(401, 'Token tidak tersedia atau tidak valid');
    }

    $stmt = $pdo->prepare(
        'SELECT u.id, u.nama, u.email, u.role, u.telepon, u.cabang, t.id AS token_id,
                TIMESTAMPDIFF(SECOND, UTC_TIMESTAMP(), t.expires_at) AS expires_in
         FROM user_tokens t JOIN users u ON u.id = t.user_id
         WHERE t.token_hash = ? AND t.expires_at > UTC_TIMESTAMP() AND u.is_active = 1'
    );
    $stmt->execute([hash('sha256', $match[1])]);
    $user = $stmt->fetch();
    if (!$user) {
        throw new ApiException(401, 'Sesi tidak valid atau kedaluwarsa');
    }
    return $user;
}

function requireRole(array $user, array $roles): void
{
    if (!in_array($user['role'], $roles, true)) {
        throw new ApiException(403, 'Anda tidak memiliki hak akses');
    }
}

function profile(array $user): array
{
    return array_intersect_key($user, array_flip(['id', 'nama', 'email', 'role', 'telepon', 'cabang', 'expires_in']));
}

function validEmail(mixed $input): string
{
    $email = is_string($input) ? trim($input) : '';
    if (strlen($email) > 150 || !filter_var($email, FILTER_VALIDATE_EMAIL)) {
        throw new ApiException(422, 'Alamat email tidak valid');
    }
    return $email;
}

function validText(mixed $input): string
{
    $value = is_string($input) ? trim($input) : '';
    if ($value === '' || mb_strlen($value) > 100) {
        throw new ApiException(422, 'Isian wajib diisi dan maksimal 100 karakter');
    }
    return $value;
}

function newPasswordHash(mixed $password): string
{
    if (!is_string($password) || mb_strlen($password) < 8 || strlen($password) > 72 ||
        str_contains($password, "\0")) {
        throw new ApiException(422, 'Kata sandi minimal 8 karakter dan maksimal 72 byte');
    }
    return password_hash($password, PASSWORD_DEFAULT);
}
