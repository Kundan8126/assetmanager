<?php
declare(strict_types=1);

function ams_depreciation_manage_run(array $body, int $runId, int $actionById): int
{
    $params = [
        $runId,
        $body['BookCode'] ?? null,
        (int) ($body['FinancialYear'] ?? 0),
        $body['PeriodStart'] ?? null,
        $body['PeriodEnd'] ?? null,
        (int) ($body['RunType'] ?? 1),
        $actionById,
    ];

    $db = ams_db();

    if ($db['driver'] === 'sqlsrv') {
        $statement = sqlsrv_query(
            $db['conn'],
            'DECLARE @OutputRunId BIGINT = ?; EXEC dbo.PRC_DEPRECIATION_RUN_MANAGE @RunId = @OutputRunId OUTPUT, @BookCode = ?, @FinancialYear = ?, @PeriodStart = ?, @PeriodEnd = ?, @RunType = ?, @ActionById = ?; SELECT @OutputRunId AS RunId;',
            $params
        );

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
        return (int) ($result[0]['RunId'] ?? $runId);
    }

    $statement = $db['conn']->prepare('DECLARE @OutputRunId BIGINT = ?; EXEC dbo.PRC_DEPRECIATION_RUN_MANAGE @RunId = @OutputRunId OUTPUT, @BookCode = ?, @FinancialYear = ?, @PeriodStart = ?, @PeriodEnd = ?, @RunType = ?, @ActionById = ?; SELECT @OutputRunId AS RunId;');
    $statement->execute($params);

    $result = [];
    do {
        $rows = $statement->fetchAll();
        if (is_array($rows) && $rows !== []) {
            $result = $rows;
        }
    } while ($statement->nextRowset());

    return (int) ($result[0]['RunId'] ?? $runId);
}

$action = strtolower(trim((string) ($_GET['action'] ?? '')));
$method = $GLOBALS['ams_method'];
$body = $GLOBALS['ams_body'];
$currentUser = $GLOBALS['ams_current_user'];

if ($action === 'list' && $method === 'GET') {
    ams_success(ams_db_exec('PRC_DEPRECIATION_RUNS_PAGE', [
        'BookCode' => ams_query_value('BookCode'),
        'Status' => ams_depreciation_status_filter(),
        'FinancialYear' => ams_query_value('FinancialYear') !== null ? (int) ams_query_value('FinancialYear') : null,
        'FromDate' => ams_query_value('FromDate'),
        'ToDate' => ams_query_value('ToDate'),
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]));
}

if ($action === 'get' && $method === 'GET') {
    ams_success(ams_first_or_null(ams_db_exec('PRC_DEPRECIATION_RUN_GET_BY_ID', [
        'RunId' => (int) ams_query_value('RunId', 0),
    ])));
}

if (($action === 'add' && $method === 'POST') || ($action === 'update' && in_array($method, ['POST', 'PUT'], true))) {
    $runId = $action === 'update'
        ? (int) ams_query_value('RunId', $body['RunId'] ?? 0)
        : (int) ($body['RunId'] ?? 0);

    $savedRunId = ams_depreciation_manage_run(
        $body,
        $runId,
        (int) ($body['ActionById'] ?? $currentUser['userId'])
    );

    $saved = null;
    if ($savedRunId > 0) {
        $saved = ams_first_or_null(ams_db_exec('PRC_DEPRECIATION_RUN_GET_BY_ID', [
            'RunId' => $savedRunId,
        ]));
    }

    ams_success($saved, $runId ? 'Depreciation run updated successfully.' : 'Depreciation run saved successfully.');
}

ams_error('Route not found.', 404);
