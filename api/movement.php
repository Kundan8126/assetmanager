<?php
declare(strict_types=1);

$action = strtolower(trim((string) ($_GET['action'] ?? '')));
$method = $GLOBALS['ams_method'];
$body = $GLOBALS['ams_body'];
$currentUser = $GLOBALS['ams_current_user'];

if ($action === 'reasons' && $method === 'GET') {
    ams_success(ams_db_exec('PRC_ASSET_MOVEMENT_REASONS_BY_TYPE', [
        'MovementTypeId' => ams_query_value('MovementTypeId') !== null ? (int) ams_query_value('MovementTypeId') : null,
    ]));
}

if ($action === 'list' && $method === 'GET') {
    $fromDate = ams_query_value('FromDate');
    if ($fromDate === null || $fromDate === '') {
        $fromDate = ams_query_value('DateFrom');
    }
    $toDate = ams_query_value('ToDate');
    if ($toDate === null || $toDate === '') {
        $toDate = ams_query_value('DateTo');
    }

    ams_success(ams_db_exec('PRC_ASSET_MOVEMENTS_PAGE', [
        'Search' => ams_query_value('Search'),
        'AssetId' => ams_query_value('AssetId') !== null ? (int) ams_query_value('AssetId') : null,
        'MovementTypeId' => ams_query_value('MovementTypeId') !== null ? (int) ams_query_value('MovementTypeId') : null,
        'FromDate' => $fromDate,
        'ToDate' => $toDate,
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]));
}

if ($action === 'get' && $method === 'GET') {
    ams_success(ams_first_or_null(ams_db_exec('PRC_ASSET_MOVEMENT_GET_BY_ID', [
        'MovementId' => (int) ams_query_value('MovementId', 0),
    ])));
}

if (($action === 'add' && $method === 'POST') || ($action === 'update' && in_array($method, ['POST', 'PUT'], true))) {
    $movementId = $action === 'update'
        ? (int) ams_query_value('MovementId', $body['MovementId'] ?? 0)
        : (int) ($body['MovementId'] ?? 0);

    $startedAt = microtime(true);
    ams_db_exec('PRC_ASSET_MOVEMENT_MANAGE', [
        'MovementId' => $movementId,
        'AssetId' => (int) ($body['AssetId'] ?? 0),
        'AuthorizedById' => !empty($body['AuthorizedById']) ? (int) $body['AuthorizedById'] : null,
        'FromParentAssetId' => !empty($body['FromParentAssetId']) ? (int) $body['FromParentAssetId'] : null,
        'ToParentAssetId' => !empty($body['ToParentAssetId']) ? (int) $body['ToParentAssetId'] : null,
        'FromLocationId' => (int) ($body['FromLocationId'] ?? 0),
        'ToLocationId' => (int) ($body['ToLocationId'] ?? 0),
        'FromCustodianId' => !empty($body['FromCustodianId']) ? (int) $body['FromCustodianId'] : null,
        'ToCustodianId' => !empty($body['ToCustodianId']) ? (int) $body['ToCustodianId'] : null,
        'MovementTypeId' => (int) ($body['MovementTypeId'] ?? 0),
        'MovedOn' => $body['MovedOn'] ?? $body['MovementOn'] ?? null,
        'MovedById' => (int) ($body['MovedById'] ?? $body['MovementById'] ?? 0),
        'MovementReasonId' => (int) ($body['MovementReasonId'] ?? 0),
        'RefNo' => $body['RefNo'] ?? null,
        'Remarks' => $body['Remarks'] ?? null,
        'ActionById' => (int) ($body['ActionById'] ?? $currentUser['userId']),
    ]);
    $elapsedMs = (int) round((microtime(true) - $startedAt) * 1000);

    ams_success([
        'MovementId' => $movementId > 0 ? $movementId : null,
        'ElapsedMs' => $elapsedMs,
    ], $movementId ? 'Movement updated successfully.' : 'Movement saved successfully.');
}

ams_error('Route not found.', 404);
