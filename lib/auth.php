<?php
declare(strict_types=1);

require_once __DIR__ . '/db.php';
require_once __DIR__ . '/session.php';

function ams_current_user(bool $validateDatabase = true): ?array
{
    $session = ams_get_auth_session();
    if (!$session || empty($session['sessionId'])) {
        return null;
    }

    if (!$validateDatabase) {
        return $session;
    }

    $rows = ams_db_exec('PRC_USER_SESSION_VALIDATE', [
        'SessionId' => $session['sessionId'],
    ]);

    $row = $rows[0] ?? null;
    if (!$row) {
        ams_clear_auth_session();
        return null;
    }

    $session['userId'] = (int) ($row['UserId'] ?? $session['userId'] ?? 0);
    $session['userCode'] = $row['UserCode'] ?? $session['userCode'] ?? '';
    $session['fullName'] = $row['FullName'] ?? $session['fullName'] ?? '';
    $session['displayName'] = $session['fullName'];
    $session['roleId'] = (int) ($row['RoleId'] ?? $session['roleId'] ?? 0);
    ams_set_auth_session($session);

    return $session;
}

function ams_require_user(): array
{
    $user = ams_current_user(true);
    if (!$user) {
        ams_error('Authentication required.', 401, ['code' => 'AUTH_REQUIRED']);
    }

    return $user;
}
