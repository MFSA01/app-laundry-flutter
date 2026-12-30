<?php

declare(strict_types=1);

date_default_timezone_set('Asia/Jakarta');
ini_set('display_errors', '0');

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Accept, Authorization');
header('Cache-Control: no-store');

if (($_SERVER['REQUEST_METHOD'] ?? '') === 'OPTIONS') {
    http_response_code(204);
    exit;
}

class ApiException extends RuntimeException
{
    public function __construct(
        public readonly int $status,
        string $message
    ) {
        parent::__construct($message);
    }
}

function response(
    bool $success,
    string $message,
    mixed $data = null,
    int $statusCode = 200
): never {
    http_response_code($statusCode);
    echo json_encode(
        [
            'success' => $success,
            'message' => $message,
            'data' => $data,
        ],
        JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES
    );
    exit;
}

function getBody(): array
{
    $raw = file_get_contents('php://input');

    if ($raw === false || trim($raw) === '') {
        return [];
    }

    try {
        $data = json_decode($raw, true, 512, JSON_THROW_ON_ERROR);
    } catch (JsonException) {
        throw new ApiException(400, 'Format JSON tidak valid');
    }

    if (!is_array($data)) {
        throw new ApiException(400, 'Body harus berupa objek JSON');
    }

    return $data;
}

function methodNotAllowed(array $allowed): never
{
    header('Allow: ' . implode(', ', $allowed));
    response(false, 'Method tidak didukung', null, 405);
}

function isDuplicateKey(PDOException $e): bool
{
    return ($e->errorInfo[0] ?? '') === '23000';
}

set_exception_handler(function (Throwable $e): void {
    global $pdo;
    if (isset($pdo) && $pdo->inTransaction()) {
        $pdo->rollBack();
    }

    if ($e instanceof ApiException) {
        response(false, $e->getMessage(), null, $e->status);
    }

    if ($e instanceof PDOException && isDuplicateKey($e)) {
        response(false, 'Data duplikat atau masih digunakan', null, 409);
    }

    error_log(get_class($e) . ' di ' . basename($e->getFile()) . ':' . $e->getLine());
    response(false, 'Terjadi kesalahan pada server', null, 500);
});
