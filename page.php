<?php
declare(strict_types=1);

require_once __DIR__ . '/lib/auth.php';
require_once __DIR__ . '/lib/http.php';

$config = ams_config();
$requestedFile = trim((string) ($_GET['file'] ?? 'index.html'));
$requestedFile = str_replace('\\', '/', $requestedFile);

if ($requestedFile === '' || str_contains($requestedFile, '..')) {
    http_response_code(404);
    exit('Page not found.');
}

$rootPath = realpath($config['app']['root']);
$fullPath = realpath($config['app']['root'] . DIRECTORY_SEPARATOR . $requestedFile);
if ($fullPath === false || !is_file($fullPath) || !str_starts_with(str_replace('\\', '/', $fullPath), str_replace('\\', '/', (string) $rootPath))) {
    http_response_code(404);
    exit('Page not found.');
}

$isLoginPage = ($requestedFile === 'pages/login.html');
$user = ams_current_user(false);

if ($isLoginPage) {
    if ($user && ams_current_user(true)) {
        ams_redirect($config['app']['home_path']);
    }
} else {
    if (!$user || !ams_current_user(true)) {
        ams_redirect($config['app']['login_path']);
    }
}

header('Content-Type: text/html; charset=utf-8');
header('Cache-Control: no-store, no-cache, must-revalidate, max-age=0');
readfile($fullPath);
