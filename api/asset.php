<?php
declare(strict_types=1);

$action = strtolower(trim((string) ($_GET['action'] ?? '')));
$method = $GLOBALS['ams_method'];
$body = $GLOBALS['ams_body'];
$currentUser = $GLOBALS['ams_current_user'];

function ams_asset_resource_config(string $resource): array
{
    return match ($resource) {
        'users' => [
            'idKey' => 'UserId',
            'listProcedure' => 'PRC_USERS_GET',
            'listParams' => [
                'Search' => ams_query_value('Search'),
                'IncludeInactive' => ams_bool_flag(ams_query_value('IncludeInactive', 0)),
                'Page' => (int) ams_query_value('Page', 1),
                'PageSize' => (int) ams_query_value('PageSize', 200),
            ],
            'getProcedure' => 'PRC_USER_GET_BY_ID',
            'getParams' => fn (int $id): array => ['UserId' => $id],
            'saveProcedure' => 'PRC_USER_MANAGE',
            'saveParams' => fn (array $payload, int $actionById): array => [
                'UserId' => (int) ($payload['UserId'] ?? 0),
                'UserCode' => $payload['UserCode'] ?? null,
                'DisplayName' => $payload['DisplayName'] ?? null,
                'FullName' => $payload['FullName'] ?? null,
                'Mobile' => $payload['Mobile'] ?? null,
                'Phone' => $payload['Phone'] ?? null,
                'Email' => $payload['Email'] ?? null,
                'IsActive' => ams_bool_flag($payload['IsActive'] ?? 1),
                'RoleId' => !empty($payload['RoleId']) ? (int) $payload['RoleId'] : null,
                'Password' => $payload['Password'] ?? null,
                'IsLoginAllowed' => ams_bool_flag($payload['IsLoginAllowed'] ?? 1),
                'ActionById' => (int) ($payload['ActionById'] ?? $actionById),
            ],
            'singular' => 'User',
        ],
        'vendors' => [
            'idKey' => 'VendorId',
            'listProcedure' => 'PRC_VENDORS_PAGE',
            'listParams' => [
                'Search' => ams_query_value('Search'),
                'IncludeInactive' => ams_bool_flag(ams_query_value('IncludeInactive', 0)),
                'Page' => (int) ams_query_value('Page', 1),
                'PageSize' => (int) ams_query_value('PageSize', 200),
            ],
            'getProcedure' => 'PRC_VENDOR_GET_BY_ID',
            'getParams' => fn (int $id): array => ['VendorId' => $id],
            'saveProcedure' => 'PRC_VENDOR_MANAGE',
            'saveParams' => fn (array $payload, int $actionById): array => [
                'VendorId' => (int) ($payload['VendorId'] ?? 0),
                'VendorCode' => $payload['VendorCode'] ?? null,
                'VendorName' => $payload['VendorName'] ?? null,
                'Mobile' => $payload['Mobile'] ?? null,
                'Phone' => $payload['Phone'] ?? null,
                'Email' => $payload['Email'] ?? null,
                'Address' => $payload['Address'] ?? null,
                'IsActive' => ams_bool_flag($payload['IsActive'] ?? 1),
                'ActionById' => (int) ($payload['ActionById'] ?? $actionById),
            ],
            'singular' => 'Vendor',
        ],
        'ownerships' => [
            'idKey' => 'OwnerId',
            'listProcedure' => 'PRC_OWNERSHIPS_PAGE',
            'listParams' => [
                'Search' => ams_query_value('Search'),
                'OwnershipTypeId' => ams_query_value('OwnershipTypeId') !== null ? (int) ams_query_value('OwnershipTypeId') : null,
                'IncludeInactive' => ams_bool_flag(ams_query_value('IncludeInactive', 0)),
                'Page' => (int) ams_query_value('Page', 1),
                'PageSize' => (int) ams_query_value('PageSize', 200),
            ],
            'getProcedure' => 'PRC_OWNERSHIP_GET_BY_ID',
            'getParams' => fn (int $id): array => ['OwnerId' => $id],
            'saveProcedure' => 'PRC_OWNERSHIP_MANAGE',
            'saveParams' => fn (array $payload, int $actionById): array => [
                'OwnerId' => (int) ($payload['OwnerId'] ?? 0),
                'OwnerCode' => $payload['OwnerCode'] ?? null,
                'OwnerName' => $payload['OwnerName'] ?? null,
                'OwnershipTypeId' => !empty($payload['OwnershipTypeId']) ? (int) $payload['OwnershipTypeId'] : null,
                'Mobile' => $payload['Mobile'] ?? null,
                'Phone' => $payload['Phone'] ?? null,
                'Email' => $payload['Email'] ?? null,
                'IsActive' => ams_bool_flag($payload['IsActive'] ?? 1),
                'ActionById' => (int) ($payload['ActionById'] ?? $actionById),
            ],
            'singular' => 'Ownership',
        ],
        'custodians' => [
            'idKey' => 'CustodianId',
            'listProcedure' => 'PRC_CUSTODIANS_PAGE',
            'listParams' => [
                'Search' => ams_query_value('Search'),
                'CustodianTypeId' => ams_query_value('CustodianTypeId') !== null ? (int) ams_query_value('CustodianTypeId') : null,
                'IncludeInactive' => ams_bool_flag(ams_query_value('IncludeInactive', 0)),
                'Page' => (int) ams_query_value('Page', 1),
                'PageSize' => (int) ams_query_value('PageSize', 200),
            ],
            'getProcedure' => 'PRC_CUSTODIAN_GET_BY_ID',
            'getParams' => fn (int $id): array => ['CustodianId' => $id],
            'saveProcedure' => 'PRC_CUSTODIAN_MANAGE',
            'saveParams' => fn (array $payload, int $actionById): array => [
                'CustodianId' => (int) ($payload['CustodianId'] ?? 0),
                'CustodianCode' => $payload['CustodianCode'] ?? null,
                'CustodianName' => $payload['CustodianName'] ?? null,
                'CustodianTypeId' => !empty($payload['CustodianTypeId']) ? (int) $payload['CustodianTypeId'] : null,
                'Mobile' => $payload['Mobile'] ?? null,
                'Phone' => $payload['Phone'] ?? null,
                'Email' => $payload['Email'] ?? null,
                'IsActive' => ams_bool_flag($payload['IsActive'] ?? 1),
                'ActionById' => (int) ($payload['ActionById'] ?? $actionById),
            ],
            'singular' => 'Custodian',
        ],
        'locations' => [
            'idKey' => 'LocationId',
            'listProcedure' => 'PRC_LOCATIONS_PAGE',
            'listParams' => [
                'Search' => ams_query_value('Search'),
                'LocationTypeId' => ams_query_value('LocationTypeId') !== null ? (int) ams_query_value('LocationTypeId') : null,
                'IncludeInactive' => ams_bool_flag(ams_query_value('IncludeInactive', 0)),
                'Page' => (int) ams_query_value('Page', 1),
                'PageSize' => (int) ams_query_value('PageSize', 200),
            ],
            'getProcedure' => 'PRC_LOCATION_GET_BY_ID',
            'getParams' => fn (int $id): array => ['LocationId' => $id],
            'saveProcedure' => 'PRC_LOCATION_MANAGE',
            'saveParams' => fn (array $payload, int $actionById): array => [
                'LocationId' => (int) ($payload['LocationId'] ?? 0),
                'LocationTypeId' => !empty($payload['LocationTypeId']) ? (int) $payload['LocationTypeId'] : null,
                'ParentLocationId' => !empty($payload['ParentLocationId']) ? (int) $payload['ParentLocationId'] : null,
                'LocationCode' => $payload['LocationCode'] ?? null,
                'LocationName' => $payload['LocationName'] ?? null,
                'IsActive' => ams_bool_flag($payload['IsActive'] ?? 1),
                'ActionById' => (int) ($payload['ActionById'] ?? $actionById),
            ],
            'singular' => 'Location',
        ],
        'tax-blocks' => [
            'idKey' => 'TaxBlockId',
            'listProcedure' => 'PRC_TAX_BLOCKS_PAGE',
            'listParams' => [
                'Search' => ams_query_value('Search'),
                'Page' => (int) ams_query_value('Page', 1),
                'PageSize' => (int) ams_query_value('PageSize', 200),
            ],
            'getProcedure' => 'PRC_TAX_BLOCK_GET_BY_ID',
            'getParams' => fn (int $id): array => ['TaxBlockId' => $id],
            'saveProcedure' => 'PRC_TAX_BLOCK_MANAGE',
            'saveParams' => fn (array $payload, int $actionById): array => [
                'TaxBlockId' => (int) ($payload['TaxBlockId'] ?? 0),
                'BlockCode' => $payload['BlockCode'] ?? null,
                'BlockName' => $payload['BlockName'] ?? null,
                'RateAnnual' => $payload['RateAnnual'] ?? null,
                'OpeningFinancialYear' => !empty($payload['OpeningFinancialYear']) ? (int) $payload['OpeningFinancialYear'] : null,
                'OpeningAsOfDate' => $payload['OpeningAsOfDate'] ?? null,
                'OpeningWDV' => $payload['OpeningWDV'] ?? null,
                'ActionById' => (int) ($payload['ActionById'] ?? $actionById),
            ],
            'singular' => 'Tax block',
        ],
        default => [],
    };
}

if ($action === 'list' && $method === 'GET') {
    ams_success(ams_db_exec('PRC_ASSETS_PAGE', [
        'Search' => ams_query_value('Search'),
        'AssetGroupId' => ams_query_value('AssetGroupId') !== null ? (int) ams_query_value('AssetGroupId') : null,
        'AssetTypeId' => ams_query_value('AssetTypeId') !== null ? (int) ams_query_value('AssetTypeId') : null,
        'StatusId' => ams_query_value('StatusId') !== null ? (int) ams_query_value('StatusId') : null,
        'LocationId' => ams_query_value('LocationId') !== null ? (int) ams_query_value('LocationId') : null,
        'VendorId' => ams_query_value('VendorId') !== null ? (int) ams_query_value('VendorId') : null,
        'OwnerId' => ams_query_value('OwnerId') !== null ? (int) ams_query_value('OwnerId') : null,
        'CustodianId' => ams_query_value('CustodianId') !== null ? (int) ams_query_value('CustodianId') : null,
        'IncludeDeleted' => ams_bool_flag(ams_query_value('IncludeDeleted', 0)),
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]));
}

if ($action === 'lookup' && $method === 'GET') {
    ams_success(ams_db_exec('PRC_ASSETS_LOOKUP_PAGE', [
        'Search' => ams_query_value('Search'),
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]));
}

if ($action === 'get' && $method === 'GET') {
    ams_success(ams_first_or_null(ams_db_exec('PRC_ASSET_GET_BY_ID', [
        'AssetId' => (int) ams_query_value('AssetId', 0),
    ])));
}

if ($action === 'attachments' && $method === 'GET') {
    ams_success(ams_db_exec('PRC_ASSET_ATTACHMENTS_LIST', [
        'AssetId' => (int) ams_query_value('AssetId', 0),
    ]));
}

if ($action === 'movement-history' && $method === 'GET') {
    ams_success(ams_db_exec('PRC_ASSET_GET_MOVEMENT_HISTORY', [
        'AssetId' => (int) ams_query_value('AssetId', 0),
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]));
}

if ($action === 'books-depreciation' && $method === 'GET') {
    ams_success(ams_db_exec('PRC_ASSET_DEPRECIATION_BOOKS_GET_BY_ASSETID', [
        'AssetId' => (int) ams_query_value('AssetId', 0),
    ]));
}

if ($action === 'tax-depreciation' && $method === 'GET') {
    ams_success(ams_db_exec('PRC_ASSET_DEPRECIATION_TAX_GET_BY_ASSETID', [
        'AssetId' => (int) ams_query_value('AssetId', 0),
    ]));
}

if ($action === 'physical-verification' && $method === 'GET') {
    ams_success(ams_db_exec('PRC_ASSET_VERIFICATION_LINE_GET_BY_ASSETID', [
        'AssetId' => (int) ams_query_value('AssetId', 0),
    ]));
}

if (($action === 'add' && $method === 'POST') || ($action === 'update' && in_array($method, ['POST', 'PUT'], true))) {
    $assetId = $action === 'update'
        ? (int) ams_query_value('AssetId', $body['AssetId'] ?? 0)
        : (int) ($body['AssetId'] ?? 0);

    $saved = ams_first_or_null(ams_db_exec('PRC_ASSET_MANAGE', [
        'AssetId' => $assetId,
        'AssetCode' => $body['AssetCode'] ?? null,
        'ParentAssetId' => !empty($body['ParentAssetId']) ? (int) $body['ParentAssetId'] : null,
        'AssetName' => $body['AssetName'] ?? null,
        'AssetGroupId' => !empty($body['AssetGroupId']) ? (int) $body['AssetGroupId'] : null,
        'LocationId' => !empty($body['LocationId']) ? (int) $body['LocationId'] : null,
        'AssetTypeId' => !empty($body['AssetTypeId']) ? (int) $body['AssetTypeId'] : null,
        'AccountingTreatmentId' => !empty($body['AccountingTreatmentId']) ? (int) $body['AccountingTreatmentId'] : null,
        'AssetDescription' => $body['AssetDescription'] ?? null,
        'IsDepreciable' => ams_bool_flag($body['IsDepreciable'] ?? 1),
        'ReadyToUseDate' => $body['ReadyToUseDate'] ?? null,
        'PutToUseDate' => $body['PutToUseDate'] ?? null,
        'DisposalTypeId' => !empty($body['DisposalTypeId']) ? (int) $body['DisposalTypeId'] : null,
        'DisposalDate' => $body['DisposalDate'] ?? null,
        'DisposalProceeds' => $body['DisposalProceeds'] ?? null,
        'PurchaseDate' => $body['PurchaseDate'] ?? null,
        'VendorId' => !empty($body['VendorId']) ? (int) $body['VendorId'] : null,
        'InvoiceNo' => $body['InvoiceNo'] ?? null,
        'InvoiceDate' => $body['InvoiceDate'] ?? null,
        'GrossBookValue' => $body['GrossBookValue'] ?? null,
        'OwnerId' => !empty($body['OwnerId']) ? (int) $body['OwnerId'] : null,
        'CustodianId' => !empty($body['CustodianId']) ? (int) $body['CustodianId'] : null,
        'StatusId' => (int) ($body['StatusId'] ?? 0),
        'Notes' => $body['Notes'] ?? null,
        'BooksMethodId' => $body['BooksMethodId'] ?? null,
        'BooksUsefulLifeMonths' => !empty($body['BooksUsefulLifeMonths']) ? (int) $body['BooksUsefulLifeMonths'] : null,
        'BooksRateAnnual' => $body['BooksRateAnnual'] ?? null,
        'BooksProrationModeId' => !empty($body['BooksProrationModeId']) ? (int) $body['BooksProrationModeId'] : 1,
        'BooksResidualValue' => $body['BooksResidualValue'] ?? null,
        'BooksResidualPercent' => $body['BooksResidualPercent'] ?? null,
        'BooksOpeningAsOfDate' => $body['BooksOpeningAsOfDate'] ?? null,
        'BooksOpeningGrossValue' => $body['BooksOpeningGrossValue'] ?? null,
        'BooksOpeningAccumDep' => $body['BooksOpeningAccumDep'] ?? null,
        'BooksLastDepToDate' => $body['BooksLastDepToDate'] ?? null,
        'BooksLastClosingNV' => $body['BooksLastClosingNV'] ?? null,
        'BooksIsDepBlocked' => ams_bool_flag($body['BooksIsDepBlocked'] ?? 0),
        'BooksBlockReason' => $body['BooksBlockReason'] ?? null,
        'TaxBlockId' => !empty($body['TaxBlockId']) ? (int) $body['TaxBlockId'] : null,
        'TaxCapitalizedCost' => $body['TaxCapitalizedCost'] ?? null,
        'ExcludeFromQuickVerification' => ams_bool_flag($body['ExcludeFromQuickVerification'] ?? 0),
        'ExcludeFromComprehensiveVerification' => ams_bool_flag($body['ExcludeFromComprehensiveVerification'] ?? 0),
        'ActionById' => (int) ($body['ActionById'] ?? $currentUser['userId']),
        'QRCodeSize' => !empty($body['QRCodeSize']) ? (int) $body['QRCodeSize'] : 1,
    ]));

    $assetCode = (string) ($saved['AssetCode'] ?? ($body['AssetCode'] ?? ''));
    $list = ams_db_exec('PRC_ASSETS_PAGE', [
        'Search' => $assetCode !== '' ? $assetCode : null,
        'AssetGroupId' => null,
        'AssetTypeId' => null,
        'StatusId' => null,
        'LocationId' => null,
        'VendorId' => null,
        'OwnerId' => null,
        'CustodianId' => null,
        'IncludeDeleted' => 0,
        'Page' => 1,
        'PageSize' => 50,
    ]);

    ams_success([
        'asset' => $saved,
        'list' => $list,
    ], $assetId ? 'Asset updated successfully.' : 'Asset saved successfully.');
}

if (($action === 'soft-delete' || $action === 'delete') && in_array($method, ['POST', 'PUT'], true)) {
    $assetId = (int) ams_query_value('AssetId', $body['AssetId'] ?? 0);
    $deletedReasonId = array_key_exists('DeletedReasonId', $body)
        ? ($body['DeletedReasonId'] === null || $body['DeletedReasonId'] === '' ? null : (int) $body['DeletedReasonId'])
        : null;

    $saved = ams_first_or_null(ams_db_exec('PRC_ASSET_SOFT_DELETE', [
        'AssetId' => $assetId,
        'DeletedReasonId' => $deletedReasonId,
        'ActionById' => (int) ($body['ActionById'] ?? $currentUser['userId']),
    ]));

    ams_success($saved, 'Asset soft deleted successfully.');
}

if ($action === 'resource-list' && $method === 'GET') {
    $resource = strtolower(trim((string) ams_query_value('resource', '')));
    $config = ams_asset_resource_config($resource);
    if ($config === []) {
        ams_error('Route not found.', 404);
    }

    ams_success(ams_db_exec($config['listProcedure'], $config['listParams']));
}

if ($action === 'resource-get' && $method === 'GET') {
    $resource = strtolower(trim((string) ams_query_value('resource', '')));
    $config = ams_asset_resource_config($resource);
    if ($config === []) {
        ams_error('Route not found.', 404);
    }

    $id = (int) ams_query_value('id', 0);
    ams_success(ams_first_or_null(ams_db_exec($config['getProcedure'], $config['getParams']($id))));
}

if ($action === 'resource-save' && in_array($method, ['POST', 'PUT'], true)) {
    $resource = strtolower(trim((string) ams_query_value('resource', '')));
    $config = ams_asset_resource_config($resource);
    if ($config === []) {
        ams_error('Route not found.', 404);
    }

    $idKey = $config['idKey'];
    if (!isset($body[$idKey])) {
        $body[$idKey] = (int) ams_query_value('id', 0);
    }

    $saved = ams_first_or_null(ams_db_exec($config['saveProcedure'], $config['saveParams']($body, (int) $currentUser['userId'])));
    ams_success($saved, ((int) ($body[$idKey] ?? 0) > 0 ? $config['singular'] . ' updated successfully.' : $config['singular'] . ' saved successfully.'));
}

if ($action === 'qr' && $method === 'GET') {
    ams_success(ams_db_exec('PRC_ASSET_QR_PAGE', [
        'Search' => ams_query_value('Search'),
        'LocationId' => ams_query_value('LocationId') !== null ? (int) ams_query_value('LocationId') : null,
        'AssetTypeId' => ams_query_value('AssetTypeId') !== null ? (int) ams_query_value('AssetTypeId') : null,
        'AssetGroupId' => ams_query_value('AssetGroupId') !== null ? (int) ams_query_value('AssetGroupId') : null,
        'StatusId' => ams_query_value('StatusId') !== null ? (int) ams_query_value('StatusId') : null,
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 100),
    ]));
}

if ($action === 'qr-export' && $method === 'POST') {
    ams_success(ams_db_exec('PRC_ASSET_QR_EXPORT', [
        'Search' => $body['Search'] ?? null,
        'LocationId' => !empty($body['LocationId']) ? (int) $body['LocationId'] : null,
        'AssetTypeId' => !empty($body['AssetTypeId']) ? (int) $body['AssetTypeId'] : null,
        'AssetGroupId' => !empty($body['AssetGroupId']) ? (int) $body['AssetGroupId'] : null,
        'StatusId' => !empty($body['StatusId']) ? (int) $body['StatusId'] : null,
        'SelectedAssetIdsCsv' => $body['SelectedAssetIdsCsv'] ?? null,
    ]));
}

ams_error('Route not found.', 404);
