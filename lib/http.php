<?php
declare(strict_types=1);

require_once __DIR__ . '/session.php';

function ams_json_response(array $payload, int $status = 200): void
{
    http_response_code($status);
    header('Content-Type: application/json; charset=utf-8');
    header('Cache-Control: no-store, no-cache, must-revalidate, max-age=0');
    echo json_encode($payload, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);
    exit;
}

function ams_success($data = null, string $message = ''): void
{
    ams_json_response([
        'success' => true,
        'message' => $message,
        'data' => $data,
    ]);
}

function ams_error(string $message, int $status = 400, array $extra = []): void
{
    ams_json_response(array_merge([
        'success' => false,
        'message' => $message,
    ], $extra), $status);
}

function ams_read_json_body(): array
{
    $raw = file_get_contents('php://input');
    if ($raw === false || trim($raw) === '') {
        return [];
    }

    $data = json_decode($raw, true);
    if (!is_array($data)) {
        ams_error('Invalid JSON payload.', 400);
    }

    return $data;
}

function ams_redirect(string $path): void
{
    header('Cache-Control: no-store, no-cache, must-revalidate, max-age=0');
    header('Location: ' . $path, true, 302);
    exit;
}

function ams_client_ip(): ?string
{
    foreach (['HTTP_X_FORWARDED_FOR', 'REMOTE_ADDR'] as $key) {
        if (!empty($_SERVER[$key])) {
            $value = trim(explode(',', (string) $_SERVER[$key])[0]);
            if ($value !== '') {
                return $value;
            }
        }
    }

    return null;
}
