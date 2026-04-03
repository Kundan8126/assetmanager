<?php
declare(strict_types=1);

function ams_env(string $key, ?string $default = null): ?string
{
    $value = getenv($key);
    if ($value === false || $value === '') {
        return $default;
    }

    return $value;
}

function ams_app_base_path(): string
{
    $scriptName = str_replace('\\', '/', (string) ($_SERVER['SCRIPT_NAME'] ?? ''));
    $basePath = str_replace('/page.php', '', $scriptName);
    $basePath = str_replace('/api/index.php', '', $basePath);
    $basePath = rtrim($basePath, '/');
    return $basePath === '' ? '' : $basePath;
}

function ams_app_path(string $path): string
{
    $basePath = ams_app_base_path();
    $cleanPath = '/' . ltrim($path, '/');
    return ($basePath === '' ? '' : $basePath) . $cleanPath;
}

function ams_config(): array
{
    static $config = null;

    if ($config !== null) {
        return $config;
    }

    $config = [
        'db' => [
            'server' => ams_env('AMS_DB_SERVER', 'LAPTOP-DLS8QKSF\\SQLEXPRESS'),
            'database' => ams_env('AMS_DB_NAME', 'AssetMangementSusystem_IISPL'),
            'username' => ams_env('AMS_DB_USER'),
            'password' => ams_env('AMS_DB_PASSWORD'),
            'trust_server_certificate' => ams_env('AMS_DB_TRUST_CERT', '1') !== '0',
        ],
        'app' => [
            'root' => dirname(__DIR__),
            'login_path' => ams_app_path('pages/login.html'),
            'home_path' => ams_app_path('index.html'),
        ],
    ];

    return $config;
}
