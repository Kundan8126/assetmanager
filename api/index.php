<?php
declare(strict_types=1);

require_once __DIR__ . '/../lib/auth.php';
require_once __DIR__ . '/../lib/http.php';
require_once __DIR__ . '/../lib/db.php';

$GLOBALS['ams_method'] = strtoupper($_SERVER['REQUEST_METHOD'] ?? 'GET');
$GLOBALS['ams_body'] = in_array($GLOBALS['ams_method'], ['POST', 'PUT', 'PATCH'], true) ? ams_read_json_body() : [];

function ams_first_or_null(array $rows)
{
    return $rows[0] ?? null;
}

function ams_bool_flag($value): int
{
    if ($value === null || $value === '') {
        return 0;
    }

    return filter_var($value, FILTER_VALIDATE_BOOL) ? 1 : (int) $value;
}

function ams_query_value(string $key, $default = null)
{
    return $_GET[$key] ?? $default;
}

function ams_depreciation_status_filter()
{
    $value = ams_query_value('Status');
    if ($value === null || $value === '') {
        return null;
    }

    return match ((int) $value) {
        181 => 1,
        182 => 2,
        183 => 3,
        184 => 4,
        default => (int) $value,
    };
}

function ams_login_payload(array $rows): array
{
    $row = $rows[0] ?? null;
    if (!$row || empty($row['IsSuccess'])) {
        ams_error((string) ($row['ErrorMessage'] ?? 'Invalid user or password.'), 401, ['code' => 'INVALID_CREDENTIALS']);
    }

    $session = [
        'sessionId' => (string) $row['SessionId'],
        'userId' => (int) $row['UserId'],
        'userCode' => (string) $row['UserCode'],
        'fullName' => (string) $row['FullName'],
        'displayName' => (string) $row['FullName'],
        'roleId' => (int) ($row['RoleId'] ?? 0),
    ];

    ams_rotate_auth_session_id();
    ams_set_auth_session($session);
    return $session;
}

function ams_map_legacy_route(): void
{
    $route = trim((string) ($_GET['route'] ?? ''), '/');
    if ($route === '' || isset($_GET['module'])) {
        return;
    }

    $segments = explode('/', $route);
    $method = $GLOBALS['ams_method'];

    if ($segments === ['users', 'login']) {
        $_GET['module'] = 'auth';
        $_GET['action'] = 'login';
        return;
    }

    if ($segments === ['users', 'logout']) {
        $_GET['module'] = 'auth';
        $_GET['action'] = 'logout';
        return;
    }

    if ($segments === ['auth', 'session']) {
        $_GET['module'] = 'auth';
        $_GET['action'] = 'session';
        return;
    }

    if ($segments === ['lookups']) {
        $_GET['module'] = 'lookup';
        $_GET['action'] = 'list';
        return;
    }

    if ($segments === ['lookups', 'locations-dropdown']) {
        $_GET['module'] = 'lookup';
        $_GET['action'] = 'locations';
        return;
    }

    if ($segments === ['lookups', 'location-parent-options']) {
        $_GET['module'] = 'lookup';
        $_GET['action'] = 'location-parent-options';
        return;
    }

    if ($segments === ['entities', 'dropdown']) {
        $_GET['module'] = 'lookup';
        $_GET['action'] = 'entities';
        return;
    }

    if ($segments === ['dashboard', 'summary']) {
        $_GET['module'] = 'dashboard';
        $_GET['action'] = 'summary';
        return;
    }

    if ($segments === ['dashboard', 'recent-activity']) {
        $_GET['module'] = 'dashboard';
        $_GET['action'] = 'recent-activity';
        return;
    }

    if ($segments === ['dashboard', 'movements']) {
        $_GET['module'] = 'dashboard';
        $_GET['action'] = 'movements';
        return;
    }

    if ($segments === ['dashboard', 'depreciation-by-group']) {
        $_GET['module'] = 'dashboard';
        $_GET['action'] = 'depreciation-by-group';
        return;
    }

    if ($segments === ['dashboard', 'verification-by-location']) {
        $_GET['module'] = 'dashboard';
        $_GET['action'] = 'verification-by-location';
        return;
    }

    if ($segments === ['verification', 'months']) {
        $_GET['module'] = 'verification';
        $_GET['action'] = 'months';
        return;
    }

    if ($segments === ['verification', 'quarters']) {
        $_GET['module'] = 'verification';
        $_GET['action'] = 'quarters';
        return;
    }

    if ($segments === ['verification', 'drives'] && $method === 'GET') {
        $_GET['module'] = 'verification';
        $_GET['action'] = 'drives-list';
        return;
    }

    if ($segments === ['verification', 'drives'] && $method === 'POST') {
        $_GET['module'] = 'verification';
        $_GET['action'] = 'drives-save';
        return;
    }

    if (count($segments) === 3 && $segments[0] === 'verification' && $segments[1] === 'drives' && $method === 'GET') {
        $_GET['module'] = 'verification';
        $_GET['action'] = 'drives-get';
        $_GET['DriveId'] = $segments[2];
        return;
    }

    if (count($segments) === 3 && $segments[0] === 'verification' && $segments[1] === 'drives' && $method === 'PUT') {
        $_GET['module'] = 'verification';
        $_GET['action'] = 'drives-save';
        $_GET['DriveId'] = $segments[2];
        return;
    }

    if (count($segments) === 4 && $segments[0] === 'verification' && $segments[1] === 'drives' && $segments[3] === 'assets' && $method === 'GET') {
        $_GET['module'] = 'verification';
        $_GET['action'] = 'drives-assets-selectable';
        $_GET['DriveId'] = $segments[2];
        return;
    }

    if (count($segments) === 4 && $segments[0] === 'verification' && $segments[1] === 'drives' && $segments[3] === 'assets' && $method === 'POST') {
        $_GET['module'] = 'verification';
        $_GET['action'] = 'drives-assets-add';
        $_GET['DriveId'] = $segments[2];
        return;
    }

    if ($segments === ['assets', 'lookup']) {
        $_GET['module'] = 'asset';
        $_GET['action'] = 'lookup';
        return;
    }

    if ($segments === ['assets', 'qr'] && $method === 'GET') {
        $_GET['module'] = 'asset';
        $_GET['action'] = 'qr';
        return;
    }

    if ($segments === ['assets', 'qr-export'] && $method === 'POST') {
        $_GET['module'] = 'asset';
        $_GET['action'] = 'qr-export';
        return;
    }

    foreach (['users', 'vendors', 'ownerships', 'custodians', 'locations', 'tax-blocks'] as $resource) {
        if ($segments === [$resource] && $method === 'GET') {
            $_GET['module'] = 'asset';
            $_GET['action'] = 'resource-list';
            $_GET['resource'] = $resource;
            return;
        }

        if ($segments === [$resource] && $method === 'POST') {
            $_GET['module'] = 'asset';
            $_GET['action'] = 'resource-save';
            $_GET['resource'] = $resource;
            return;
        }

        if (count($segments) === 2 && $segments[0] === $resource && $method === 'GET') {
            $_GET['module'] = 'asset';
            $_GET['action'] = 'resource-get';
            $_GET['resource'] = $resource;
            $_GET['id'] = $segments[1];
            return;
        }

        if (count($segments) === 2 && $segments[0] === $resource && $method === 'PUT') {
            $_GET['module'] = 'asset';
            $_GET['action'] = 'resource-save';
            $_GET['resource'] = $resource;
            $_GET['id'] = $segments[1];
            return;
        }
    }

    if ($segments === ['assets'] && $method === 'GET') {
        $_GET['module'] = 'asset';
        $_GET['action'] = 'list';
        return;
    }

    if ($segments === ['assets'] && $method === 'POST') {
        $_GET['module'] = 'asset';
        $_GET['action'] = 'add';
        return;
    }

    if (count($segments) === 2 && $segments[0] === 'assets' && $method === 'GET') {
        $_GET['module'] = 'asset';
        $_GET['action'] = 'get';
        $_GET['AssetId'] = $segments[1];
        return;
    }

    if (count($segments) === 2 && $segments[0] === 'assets' && $method === 'PUT') {
        $_GET['module'] = 'asset';
        $_GET['action'] = 'update';
        $_GET['AssetId'] = $segments[1];
        return;
    }

    if ($segments === ['movements', 'reasons']) {
        $_GET['module'] = 'movement';
        $_GET['action'] = 'reasons';
        return;
    }

    if ($segments === ['movements'] && $method === 'GET') {
        $_GET['module'] = 'movement';
        $_GET['action'] = 'list';
        return;
    }

    if ($segments === ['movements'] && $method === 'POST') {
        $_GET['module'] = 'movement';
        $_GET['action'] = 'add';
        return;
    }

    if (count($segments) === 2 && $segments[0] === 'movements' && $method === 'GET') {
        $_GET['module'] = 'movement';
        $_GET['action'] = 'get';
        $_GET['MovementId'] = $segments[1];
        return;
    }

    if (count($segments) === 2 && $segments[0] === 'movements' && $method === 'PUT') {
        $_GET['module'] = 'movement';
        $_GET['action'] = 'update';
        $_GET['MovementId'] = $segments[1];
        return;
    }

    if ($segments === ['depreciation', 'runs'] && $method === 'GET') {
        $_GET['module'] = 'depreciation';
        $_GET['action'] = 'list';
        return;
    }

    if ($segments === ['depreciation', 'runs'] && $method === 'POST') {
        $_GET['module'] = 'depreciation';
        $_GET['action'] = 'add';
        return;
    }

    if (count($segments) === 3 && $segments[0] === 'depreciation' && $segments[1] === 'runs' && $method === 'GET') {
        $_GET['module'] = 'depreciation';
        $_GET['action'] = 'get';
        $_GET['RunId'] = $segments[2];
        return;
    }

    if (count($segments) === 3 && $segments[0] === 'depreciation' && $segments[1] === 'runs' && $method === 'PUT') {
        $_GET['module'] = 'depreciation';
        $_GET['action'] = 'update';
        $_GET['RunId'] = $segments[2];
        return;
    }

    if ($segments === ['unregistered-reports'] && $method === 'GET') {
        $_GET['module'] = 'report';
        $_GET['action'] = 'list';
        return;
    }

    if ($segments === ['unregistered-reports'] && $method === 'POST') {
        $_GET['module'] = 'report';
        $_GET['action'] = 'add';
        return;
    }

    if (count($segments) === 2 && $segments[0] === 'unregistered-reports' && $method === 'GET') {
        $_GET['module'] = 'report';
        $_GET['action'] = 'get';
        $_GET['ReportId'] = $segments[1];
        return;
    }

    if (count($segments) === 2 && $segments[0] === 'unregistered-reports' && $method === 'PUT') {
        $_GET['module'] = 'report';
        $_GET['action'] = 'update';
        $_GET['ReportId'] = $segments[1];
        return;
    }
}

ams_map_legacy_route();

$module = strtolower(trim((string) ($_GET['module'] ?? '')));
$action = strtolower(trim((string) ($_GET['action'] ?? '')));

if ($module === 'auth') {
    if ($action === 'login' && $GLOBALS['ams_method'] === 'POST') {
        $body = $GLOBALS['ams_body'];
        $userCode = trim((string) ($body['UserCode'] ?? $body['userCode'] ?? ''));
        $password = (string) ($body['Password'] ?? $body['password'] ?? '');

        if ($userCode === '') {
            ams_error('User Code is required.', 422);
        }

        if ($password === '') {
            ams_error('Password is required.', 422);
        }

        $session = ams_login_payload(ams_db_exec('PRC_USER_LOGIN', [
            'UserCode' => $userCode,
            'Password' => $password,
            'ClientIp' => ams_client_ip(),
            'UserAgent' => substr((string) ($_SERVER['HTTP_USER_AGENT'] ?? ''), 0, 400),
        ]));

        ams_success($session, 'Login successful.');
    }

    if ($action === 'logout' && $GLOBALS['ams_method'] === 'POST') {
        $session = ams_get_auth_session();
        if ($session && !empty($session['sessionId'])) {
            ams_db_exec('PRC_USER_LOGOUT', [
                'SessionId' => $session['sessionId'],
                'EndReason' => 'LOGOUT',
            ]);
        }

        ams_clear_auth_session();
        ams_success(null, 'Logout successful.');
    }

    if ($action === 'session' && $GLOBALS['ams_method'] === 'GET') {
        $session = ams_current_user(true);
        if (!$session) {
            ams_error('No active session.', 401, ['code' => 'NO_SESSION']);
        }

        ams_success($session);
    }

    ams_error('Route not found.', 404);
}

if ($module === 'lookup') {
    $currentUser = ams_require_user();
    $GLOBALS['ams_current_user'] = $currentUser;

    if ($action === 'list' && $GLOBALS['ams_method'] === 'GET') {
        ams_success(ams_db_exec('PRC_LOOKUP_GET', [
            'LUMasterId' => (int) ams_query_value('LUMasterId', 0),
            'UiMode' => (int) ams_query_value('UiMode', 0),
            'HeaderText' => ams_query_value('HeaderText'),
        ]));
    }

    if ($action === 'entities' && $GLOBALS['ams_method'] === 'GET') {
        ams_success(ams_db_exec('PRC_ENTITIES_DROPDOWN', [
            'EntityId' => (int) ams_query_value('EntityId', 0),
            'EntityFilterId' => ams_query_value('EntityFilterId') !== null ? (int) ams_query_value('EntityFilterId') : null,
            'Search' => ams_query_value('Search'),
            'IncludeInactive' => ams_bool_flag(ams_query_value('IncludeInactive', 0)),
            'IncludeHeader' => ams_bool_flag(ams_query_value('IncludeHeader', 1)),
            'HeaderId' => (int) ams_query_value('HeaderId', 0),
            'HeaderVal' => ams_query_value('HeaderVal', ''),
        ]));
    }

    if ($action === 'locations' && $GLOBALS['ams_method'] === 'GET') {
        ams_success(ams_db_exec('PRC_LOCATIONS_DROPDOWN', [
            'Search' => ams_query_value('Search'),
            'LocationTypeId' => ams_query_value('LocationTypeId') !== null ? (int) ams_query_value('LocationTypeId') : null,
            'IncludeInactive' => ams_bool_flag(ams_query_value('IncludeInactive', 1)),
            'IncludeHeader' => ams_bool_flag(ams_query_value('IncludeHeader', 1)),
            'HeaderId' => (int) ams_query_value('HeaderId', 0),
            'HeaderVal' => ams_query_value('HeaderVal', 'Select Location'),
        ]));
    }

    if ($action === 'location-parent-options' && $GLOBALS['ams_method'] === 'GET') {
        ams_success(ams_db_exec('PRC_LOCATION_PARENT_OPTIONS', [
            'ExcludeLocationId' => ams_query_value('CurrentLocationId') !== null
                ? (int) ams_query_value('CurrentLocationId')
                : (ams_query_value('ExcludeLocationId') !== null ? (int) ams_query_value('ExcludeLocationId') : null),
            'IncludeInactive' => ams_bool_flag(ams_query_value('IncludeInactive', 1)),
        ]));
    }

    ams_error('Route not found.', 404);
}

$currentUser = ams_require_user();
$GLOBALS['ams_current_user'] = $currentUser;

if ($module === 'dashboard') {
    if ($action === 'summary' && $GLOBALS['ams_method'] === 'GET') {
        ams_success(ams_first_or_null(ams_db_exec('PRC_DASHBOARD_SUMMARY')));
    }

    if ($action === 'recent-activity' && $GLOBALS['ams_method'] === 'GET') {
        ams_success(ams_db_exec('PRC_DASHBOARD_RECENT_ACTIVITY', [
            'Days' => (int) ams_query_value('Days', 30),
        ]));
    }

    if ($action === 'movements' && $GLOBALS['ams_method'] === 'GET') {
        ams_success(ams_first_or_null(ams_db_exec('PRC_DASHBOARD_ASSET_MOVEMENTS')));
    }

    if ($action === 'depreciation-by-group' && $GLOBALS['ams_method'] === 'GET') {
        ams_success(ams_db_exec('PRC_DASHBOARD_DEPRECIATION_BY_GROUP'));
    }

    if ($action === 'verification-by-location' && $GLOBALS['ams_method'] === 'GET') {
        ams_success(ams_db_exec('PRC_DASHBOARD_VERIFICATION_BY_LOCATION'));
    }

    ams_error('Route not found.', 404);
}

if ($module === 'verification') {
    if ($action === 'months' && $GLOBALS['ams_method'] === 'GET') {
        ams_success(ams_db_exec('PRC_ASSET_VERIFICATION_GET_MONTHS'));
    }

    if ($action === 'quarters' && $GLOBALS['ams_method'] === 'GET') {
        ams_success(ams_db_exec('PRC_ASSET_VERIFICATION_GET_QUARTERS'));
    }

    if ($action === 'drives-list' && $GLOBALS['ams_method'] === 'GET') {
        ams_success(ams_db_exec('PRC_ASSET_VERIFICATION_DRIVES_PAGE', [
            'Search' => ams_query_value('Search'),
            'DriveTypeId' => ams_query_value('DriveTypeId') !== null ? (int) ams_query_value('DriveTypeId') : null,
            'DriveStatusId' => ams_query_value('DriveStatusId') !== null ? (int) ams_query_value('DriveStatusId') : null,
            'Page' => (int) ams_query_value('Page', 1),
            'PageSize' => (int) ams_query_value('PageSize', 200),
        ]));
    }

    if ($action === 'drives-get' && $GLOBALS['ams_method'] === 'GET') {
        ams_success(ams_first_or_null(ams_db_exec('PRC_ASSET_VERIFICATION_DRIVE_GET_BY_ID', [
            'DriveId' => (int) ams_query_value('DriveId', 0),
        ])));
    }

    if ($action === 'drives-save' && in_array($GLOBALS['ams_method'], ['POST', 'PUT'], true)) {
        $body = $GLOBALS['ams_body'];
        $driveId = (int) ams_query_value('DriveId', $body['DriveId'] ?? 0);
        $saved = ams_first_or_null(ams_db_exec('PRC_ASSET_VERIFICATION_DRIVE_MANAGE', [
            'DriveId' => $driveId,
            'DriveName' => $body['DriveName'] ?? null,
            'DriveTypeId' => (int) ($body['DriveTypeId'] ?? 0),
            'DriveOwnerId' => !empty($body['DriveOwnerId']) ? (int) $body['DriveOwnerId'] : null,
            'VerificationYear' => !empty($body['VerificationYear']) ? (int) $body['VerificationYear'] : null,
            'VerificationMonthId' => !empty($body['VerificationMonthId']) ? (int) $body['VerificationMonthId'] : null,
            'VerificationQuarterId' => !empty($body['VerificationQuarterId']) ? (int) $body['VerificationQuarterId'] : null,
            'VerificationDate' => $body['VerificationDate'] ?? null,
            'Notes' => $body['Notes'] ?? null,
            'ActionById' => (int) ($body['ActionById'] ?? $currentUser['userId']),
        ]));
        ams_success($saved, $driveId ? 'Verification drive updated successfully.' : 'Verification drive saved successfully.');
    }

    if ($action === 'drives-assets-selectable' && $GLOBALS['ams_method'] === 'GET') {
        ams_success(ams_db_exec('PRC_ASSET_VERIFICATION_GET_SELECTABLE_ASSETS', [
            'DriveId' => (int) ams_query_value('DriveId', 0),
            'AssetGroupId' => ams_query_value('AssetGroupId') !== null ? (int) ams_query_value('AssetGroupId') : null,
            'AssetTypeId' => ams_query_value('AssetTypeId') !== null ? (int) ams_query_value('AssetTypeId') : null,
            'LocationId' => ams_query_value('LocationId') !== null ? (int) ams_query_value('LocationId') : null,
            'VendorId' => ams_query_value('VendorId') !== null ? (int) ams_query_value('VendorId') : null,
            'OwnerId' => ams_query_value('OwnerId') !== null ? (int) ams_query_value('OwnerId') : null,
            'CustodianId' => ams_query_value('CustodianId') !== null ? (int) ams_query_value('CustodianId') : null,
            'Search' => ams_query_value('Search'),
            'Page' => (int) ams_query_value('Page', 1),
            'PageSize' => (int) ams_query_value('PageSize', 100),
        ]));
    }

    if ($action === 'drives-assets-add' && $GLOBALS['ams_method'] === 'POST') {
        $body = $GLOBALS['ams_body'];
        $driveId = (int) ams_query_value('DriveId', 0);
        $assetIds = $body['AssetIds'] ?? [];
        if (!is_array($assetIds) || empty($assetIds)) {
            ams_error('AssetIds is required and must be an array.', 422);
        }

        $db = ams_db();
        $sql = "DECLARE @AssetIds dbo.AssetIdListType;\n";
        foreach ($assetIds as $id) {
            if ((int)$id > 0) $sql .= "INSERT INTO @AssetIds (AssetId) VALUES (" . (int)$id . ");\n";
        }
        $sql .= "EXEC dbo.PRC_ASSET_VERIFICATION_ADD_SELECTED_ASSETS @DriveId = " . (int)$driveId . ", @AssetIds = @AssetIds, @ActionById = " . (int)$currentUser['userId'] . ";";

        if ($db['driver'] === 'pdo') {
            $stmt = $db['conn']->prepare($sql);
            $stmt->execute();
        } else {
            sqlsrv_query($db['conn'], $sql);
        }
        
        ams_success(null, 'Assets added to drive successfully.');
    }

    ams_error('Route not found.', 404);
}

$moduleFile = match ($module) {
    'asset' => __DIR__ . '/asset.php',
    'movement' => __DIR__ . '/movement.php',
    'audit' => __DIR__ . '/audit.php',
    'depreciation' => __DIR__ . '/depreciation.php',
    'report' => __DIR__ . '/report.php',
    default => null,
};

if ($moduleFile === null || !is_file($moduleFile)) {
    ams_error('Route not found.', 404);
}

try {
    require $moduleFile;
} catch (Throwable $error) {
    ams_error($error->getMessage() !== '' ? $error->getMessage() : 'Server error.', 500);
}
