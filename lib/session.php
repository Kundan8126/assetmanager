<?php
declare(strict_types=1);

require_once __DIR__ . '/config.php';

function ams_start_session(): void
{
    if (session_status() === PHP_SESSION_ACTIVE) {
        return;
    }

    $secure = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off');

    session_set_cookie_params([
        'lifetime' => 0,
        'path' => '/',
        'domain' => '',
        'secure' => $secure,
        'httponly' => true,
        'samesite' => 'Lax',
    ]);

    session_name('AMSSESSID');
    session_start();
}

function ams_rotate_auth_session_id(): void
{
    ams_start_session();
    session_regenerate_id(true);
}

function ams_get_auth_session(): ?array
{
    ams_start_session();
    $auth = $_SESSION['ams_auth'] ?? null;
    return is_array($auth) ? $auth : null;
}

function ams_set_auth_session(array $auth): void
{
    ams_start_session();
    $_SESSION['ams_auth'] = $auth;
}

function ams_clear_auth_session(): void
{
    ams_start_session();
    unset($_SESSION['ams_auth']);
    $_SESSION = [];

    if (ini_get('session.use_cookies')) {
        $params = session_get_cookie_params();
        setcookie(session_name(), '', time() - 3600, $params['path'], $params['domain'], (bool) $params['secure'], (bool) $params['httponly']);
    }

    session_destroy();
}
