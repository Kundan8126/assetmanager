<?php
declare(strict_types=1);

require_once __DIR__ . '/config.php';
require_once __DIR__ . '/http.php';

function ams_db(): array
{
    static $connection = null;

    if ($connection !== null) {
        return $connection;
    }

    $config = ams_config()['db'];

    if (extension_loaded('sqlsrv')) {
        $info = [
            'Database' => $config['database'],
            'CharacterSet' => 'UTF-8',
            'TrustServerCertificate' => $config['trust_server_certificate'],
        ];

        if ($config['username'] !== null) {
            $info['UID'] = $config['username'];
            $info['PWD'] = $config['password'] ?? '';
        }

        $conn = sqlsrv_connect($config['server'], $info);
        if ($conn === false) {
            ams_error(ams_db_error_message(), 500);
        }

        $connection = ['driver' => 'sqlsrv', 'conn' => $conn];
        return $connection;
    }

    if (extension_loaded('pdo_sqlsrv')) {
        $dsn = sprintf('sqlsrv:Server=%s;Database=%s;TrustServerCertificate=%s', $config['server'], $config['database'], $config['trust_server_certificate'] ? '1' : '0');
        $options = [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        ];

        if (defined('PDO::SQLSRV_ATTR_FETCHES_DATETIME_TYPE')) {
            $options[PDO::SQLSRV_ATTR_FETCHES_DATETIME_TYPE] = false;
        }

        try {
            $pdo = $config['username'] !== null
                ? new PDO($dsn, $config['username'], $config['password'] ?? '', $options)
                : new PDO($dsn, null, null, $options);

            $connection = ['driver' => 'pdo', 'conn' => $pdo];
            return $connection;
        } catch (Throwable $error) {
        }
    }

    ams_error('SQL Server driver not available. Enable sqlsrv or pdo_sqlsrv in PHP.', 500);
}

function ams_db_error_message(): string
{
    if (!function_exists('sqlsrv_errors')) {
        return 'Unable to connect to the database.';
    }

    $errors = sqlsrv_errors(SQLSRV_ERR_ERRORS);
    if (!is_array($errors) || !$errors) {
        return 'Unable to connect to the database.';
    }

    $parts = [];
    foreach ($errors as $error) {
        $parts[] = trim((string) ($error['message'] ?? 'SQL Server error'));
    }

    return implode(' ', $parts);
}

function ams_db_exec(string $procedure, array $params = []): array
{
    $db = ams_db();
    return $db['driver'] === 'pdo'
        ? ams_db_exec_pdo($db['conn'], $procedure, $params)
        : ams_db_exec_sqlsrv($db['conn'], $procedure, $params);
}

function ams_db_exec_pdo(PDO $pdo, string $procedure, array $params): array
{
    $placeholders = [];
    foreach (array_keys($params) as $name) {
        $placeholders[] = '@' . $name . ' = ?';
    }

    $sql = 'EXEC dbo.' . $procedure . (count($placeholders) ? ' ' . implode(', ', $placeholders) : '');
    $statement = $pdo->prepare($sql);
    $statement->execute(array_values($params));

    $result = [];
    do {
        $rows = $statement->fetchAll();
        if (is_array($rows) && $rows !== []) {
            $result = $rows;
        }
    } while ($statement->nextRowset());

    return ams_normalize_rows($result);
}

function ams_db_exec_sqlsrv($conn, string $procedure, array $params): array
{
    $placeholders = [];
    $values = [];

    foreach ($params as $name => $value) {
        $placeholders[] = '@' . $name . ' = ?';
        $values[] = [$value, SQLSRV_PARAM_IN];
    }

    $sql = 'EXEC dbo.' . $procedure . (count($placeholders) ? ' ' . implode(', ', $placeholders) : '');
    $statement = sqlsrv_query($conn, $sql, $values);

    if ($statement === false) {
        ams_error(ams_db_error_message(), 500);
    }

    $result = [];
    do {
        $rows = [];
        while (($row = sqlsrv_fetch_array($statement, SQLSRV_FETCH_ASSOC)) !== null) {
            $rows[] = $row;
        }

        if ($rows !== []) {
            $result = $rows;
        }
    } while (sqlsrv_next_result($statement));

    sqlsrv_free_stmt($statement);

    return ams_normalize_rows($result);
}

function ams_normalize_rows(array $rows): array
{
    foreach ($rows as &$row) {
        foreach ($row as $key => $value) {
            if ($value instanceof DateTimeInterface) {
                $row[$key] = $value->format('Y-m-d H:i:s');
            }
        }
    }

    return $rows;
}
