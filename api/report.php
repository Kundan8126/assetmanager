<?php
declare(strict_types=1);

$action = strtolower(trim((string) ($_GET['action'] ?? '')));
$method = $GLOBALS['ams_method'];
$body = $GLOBALS['ams_body'];
$currentUser = $GLOBALS['ams_current_user'];

if ($action === 'list' && $method === 'GET') {
    ams_success(ams_db_exec('PRC_ASSET_UNREGISTERED_REPORTS_PAGE', [
        'Search' => ams_query_value('Search'),
        'LocationId' => ams_query_value('LocationId') !== null ? (int) ams_query_value('LocationId') : null,
        'ReportStatusId' => ams_query_value('ReportStatusId') !== null ? (int) ams_query_value('ReportStatusId') : null,
        'ResolutionStatusId' => ams_query_value('ResolutionStatusId') !== null ? (int) ams_query_value('ResolutionStatusId') : null,
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]));
}

if ($action === 'get' && $method === 'GET') {
    ams_success(ams_first_or_null(ams_db_exec('PRC_ASSET_UNREGISTERED_REPORT_GET_BY_ID', [
        'ReportId' => (int) ams_query_value('ReportId', 0),
    ])));
}

if (($action === 'add' && $method === 'POST') || ($action === 'update' && in_array($method, ['POST', 'PUT'], true))) {
    $reportId = $action === 'update'
        ? (int) ams_query_value('ReportId', $body['ReportId'] ?? 0)
        : (int) ($body['ReportId'] ?? 0);

    $saved = ams_first_or_null(ams_db_exec('PRC_ASSET_UNREGISTERED_REPORT_MANAGE', [
        'ReportId' => $reportId,
        'LocationId' => (int) ($body['LocationId'] ?? 0),
        'ObservedAssetName' => $body['ObservedAssetName'] ?? null,
        'ObservedDescription' => $body['ObservedDescription'] ?? null,
        'ObserverRemarks' => $body['ObserverRemarks'] ?? null,
        'ObservedOn' => $body['ObservedOn'] ?? null,
        'ObserverId' => (int) ($body['ObserverId'] ?? 0),
        'ReportStatusId' => (int) ($body['ReportStatusId'] ?? 0),
        'ResolutionStatusId' => !empty($body['ResolutionStatusId']) ? (int) $body['ResolutionStatusId'] : null,
        'ResolutionNotes' => $body['ResolutionNotes'] ?? null,
        'ResolvedOn' => $body['ResolvedOn'] ?? null,
        'ResolvedById' => !empty($body['ResolvedById']) ? (int) $body['ResolvedById'] : null,
        'LinkedAssetId' => !empty($body['LinkedAssetId']) ? (int) $body['LinkedAssetId'] : null,
        'CreatedAssetId' => !empty($body['CreatedAssetId']) ? (int) $body['CreatedAssetId'] : null,
        'ActionById' => (int) ($body['ActionById'] ?? $currentUser['userId']),
    ]));

    ams_success($saved, $reportId ? 'Report updated successfully.' : 'Report created successfully.');
}

$reportActions = [
    'fixed-asset-register' => ['procedure' => 'PRC_RPT_FIXED_ASSET_REGISTER', 'params' => [
        'LocationId' => ams_query_value('LocationId') !== null ? (int) ams_query_value('LocationId') : null,
        'AssetGroupId' => ams_query_value('AssetGroupId') !== null ? (int) ams_query_value('AssetGroupId') : null,
        'AssetTypeId' => ams_query_value('AssetTypeId') !== null ? (int) ams_query_value('AssetTypeId') : null,
        'StatusId' => ams_query_value('StatusId') !== null ? (int) ams_query_value('StatusId') : null,
        'AsOfDateFrom' => ams_query_value('AsOfDateFrom'),
        'AsOfDateTo' => ams_query_value('AsOfDateTo'),
        'CustodianId' => ams_query_value('CustodianId') !== null ? (int) ams_query_value('CustodianId') : null,
        'OwnerId' => ams_query_value('OwnerId') !== null ? (int) ams_query_value('OwnerId') : null,
        'ShowOnlyDeleted' => ams_bool_flag(ams_query_value('ShowOnlyDeleted', 0)),
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]],
    'depreciation-summary' => ['procedure' => 'PRC_RPT_DEPRECIATION_SUMMARY', 'params' => [
        'AssetGroupId' => ams_query_value('AssetGroupId') !== null ? (int) ams_query_value('AssetGroupId') : null,
        'PeriodStart' => ams_query_value('PeriodStart'),
        'PeriodEnd' => ams_query_value('PeriodEnd'),
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]],
    'depreciation-run-detail' => ['procedure' => 'PRC_RPT_DEPRECIATION_RUN_DETAIL', 'params' => [
        'RunId' => ams_query_value('RunId') !== null ? (int) ams_query_value('RunId') : null,
        'Search' => ams_query_value('Search'),
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]],
    'asset-movement-history' => ['procedure' => 'PRC_RPT_ASSET_MOVEMENT_HISTORY', 'params' => [
        'AssetId' => ams_query_value('AssetId') !== null ? (int) ams_query_value('AssetId') : null,
        'AssetCode' => ams_query_value('AssetCode'),
        'FromLocationId' => ams_query_value('FromLocationId') !== null ? (int) ams_query_value('FromLocationId') : null,
        'ToLocationId' => ams_query_value('ToLocationId') !== null ? (int) ams_query_value('ToLocationId') : null,
        'MovementTypeId' => ams_query_value('MovementTypeId') !== null ? (int) ams_query_value('MovementTypeId') : null,
        'DateFrom' => ams_query_value('DateFrom'),
        'DateTo' => ams_query_value('DateTo'),
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]],
    'asset-verification-summary' => ['procedure' => 'PRC_RPT_VERIFICATION_SUMMARY', 'params' => [
        'DriveId' => ams_query_value('DriveId') !== null ? (int) ams_query_value('DriveId') : null,
        'LocationId' => ams_query_value('LocationId') !== null ? (int) ams_query_value('LocationId') : null,
        'DriveStatusId' => ams_query_value('DriveStatusId') !== null ? (int) ams_query_value('DriveStatusId') : null,
        'DateFrom' => ams_query_value('DateFrom'),
        'DateTo' => ams_query_value('DateTo'),
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]],
    'unregistered-assets' => ['procedure' => 'PRC_RPT_UNREGISTERED_ASSETS', 'params' => [
        'LocationId' => ams_query_value('LocationId') !== null ? (int) ams_query_value('LocationId') : null,
        'ReportStatusId' => ams_query_value('ReportStatusId') !== null ? (int) ams_query_value('ReportStatusId') : null,
        'ResolutionStatusId' => ams_query_value('ResolutionStatusId') !== null ? (int) ams_query_value('ResolutionStatusId') : null,
        'ReportedDateFrom' => ams_query_value('ReportedDateFrom'),
        'ReportedDateTo' => ams_query_value('ReportedDateTo'),
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]],
    'asset-by-location' => ['procedure' => 'PRC_RPT_ASSET_BY_LOCATION', 'params' => [
        'LocationId' => ams_query_value('LocationId') !== null ? (int) ams_query_value('LocationId') : null,
        'AsOfDateFrom' => ams_query_value('AsOfDateFrom'),
        'AsOfDateTo' => ams_query_value('AsOfDateTo'),
        'AssetGroupId' => ams_query_value('AssetGroupId') !== null ? (int) ams_query_value('AssetGroupId') : null,
        'StatusId' => ams_query_value('StatusId') !== null ? (int) ams_query_value('StatusId') : null,
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]],
    'asset-by-custodian' => ['procedure' => 'PRC_RPT_ASSET_BY_CUSTODIAN', 'params' => [
        'CustodianId' => ams_query_value('CustodianId') !== null ? (int) ams_query_value('CustodianId') : null,
        'LocationId' => ams_query_value('LocationId') !== null ? (int) ams_query_value('LocationId') : null,
        'StatusId' => ams_query_value('StatusId') !== null ? (int) ams_query_value('StatusId') : null,
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]],
    'asset-by-vendor' => ['procedure' => 'PRC_RPT_ASSET_BY_VENDOR', 'params' => [
        'VendorId' => ams_query_value('VendorId') !== null ? (int) ams_query_value('VendorId') : null,
        'PurchaseDateFrom' => ams_query_value('PurchaseDateFrom'),
        'PurchaseDateTo' => ams_query_value('PurchaseDateTo'),
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]],
    'depreciation-run-due' => ['procedure' => 'PRC_RPT_DEPRECIATION_RUN_DUE', 'params' => [
        'AsOfDate' => ams_query_value('AsOfDate'),
        'AssetGroupId' => ams_query_value('AssetGroupId') !== null ? (int) ams_query_value('AssetGroupId') : null,
        'StatusFilter' => ams_query_value('StatusFilter', 'ALL'),
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]],
    'verification-drive-due' => ['procedure' => 'PRC_RPT_VERIFICATION_DRIVE_DUE', 'params' => [
        'AsOfDate' => ams_query_value('AsOfDate'),
        'LocationId' => ams_query_value('LocationId') !== null ? (int) ams_query_value('LocationId') : null,
        'AssetGroupId' => ams_query_value('AssetGroupId') !== null ? (int) ams_query_value('AssetGroupId') : null,
        'StatusFilter' => ams_query_value('StatusFilter', 'ALL'),
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]],
];

if (isset($reportActions[$action]) && $method === 'GET') {
    $config = $reportActions[$action];
    ams_success(ams_db_exec($config['procedure'], $config['params']));
}

ams_error('Route not found.', 404);
