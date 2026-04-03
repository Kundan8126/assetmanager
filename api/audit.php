<?php
declare(strict_types=1);

$action = strtolower(trim((string) ($_GET['action'] ?? '')));
$method = $GLOBALS['ams_method'];

function ams_audit_action_query_value(): ?string
{
    $raw = ams_query_value('AuditAction');
    if ($raw === null) {
        return null;
    }

    $value = strtoupper(trim((string) $raw));
    if ($value === '' || $value === '0') {
        return null;
    }

    return match ($value) {
        '211', 'ADD', 'A', 'I' => 'I',
        '212', 'UPDATE', 'U' => 'U',
        '213', 'DELETE', 'D' => 'D',
        '214', 'SNAPSHOT', 'S' => 'S',
        default => strlen($value) === 1 ? $value : null,
    };
}

if ($action === 'actions' && $method === 'GET') {
    $uiMode = (int) ams_query_value('UiMode', 1);
    $headerText = (string) ams_query_value('HeaderText', 'All Actions');

    $rows = ams_db_exec('PRC_LOOKUP_GET', [
        'LUMasterId' => 21,
        'UiMode' => $uiMode,
        'HeaderText' => $headerText,
    ]);

    $mapped = array_map(static function (array $row): array {
        $text = trim((string) ($row['Text'] ?? ''));
        $value = match (strtoupper($text)) {
            'ADD' => 'I',
            'UPDATE' => 'U',
            'DELETE' => 'D',
            'SNAPSHOT' => 'S',
            default => (string) ($row['Value'] ?? ''),
        };

        return [
            'Value' => $value,
            'Text' => $text,
            'SortOrder' => $row['SortOrder'] ?? 0,
        ];
    }, $rows);

    $actionRows = array_values(array_filter($mapped, static function (array $row): bool {
        return trim((string) ($row['Value'] ?? '')) !== '' && trim((string) ($row['Value'] ?? '')) !== '0';
    }));

    if ($actionRows === []) {
        $fallback = [];
        if (in_array($uiMode, [1, 2, 3], true)) {
            $fallback[] = [
                'Value' => '0',
                'Text' => $headerText,
                'SortOrder' => -999999,
            ];
        }

        $fallback[] = ['Value' => 'I', 'Text' => 'Add', 'SortOrder' => 1];
        $fallback[] = ['Value' => 'U', 'Text' => 'Update', 'SortOrder' => 2];
        $fallback[] = ['Value' => 'D', 'Text' => 'Delete', 'SortOrder' => 3];

        ams_success($fallback);
    }

    ams_success($mapped);
}

$auditActions = [
    'asset-register' => ['procedure' => 'PRC_AUDIT_RPT_ASSET_REGISTER', 'params' => [
        'AuditAction' => ams_audit_action_query_value(),
        'AssetId' => ams_query_value('AssetId') !== null ? (int) ams_query_value('AssetId') : null,
        'UserId' => ams_query_value('UserId') !== null ? (int) ams_query_value('UserId') : null,
        'DateFrom' => ams_query_value('DateFrom'),
        'DateTo' => ams_query_value('DateTo'),
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]],
    'asset-attachments' => ['procedure' => 'PRC_AUDIT_RPT_ASSET_ATTACHMENTS', 'params' => [
        'AuditAction' => ams_audit_action_query_value(),
        'AssetId' => ams_query_value('AssetId') !== null ? (int) ams_query_value('AssetId') : null,
        'AttachmentId' => ams_query_value('AttachmentId') !== null ? (int) ams_query_value('AttachmentId') : null,
        'UserId' => ams_query_value('UserId') !== null ? (int) ams_query_value('UserId') : null,
        'DateFrom' => ams_query_value('DateFrom'),
        'DateTo' => ams_query_value('DateTo'),
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]],
    'asset-movements' => ['procedure' => 'PRC_AUDIT_RPT_ASSET_MOVEMENTS', 'params' => [
        'AuditAction' => ams_audit_action_query_value(),
        'MovementId' => ams_query_value('MovementId') !== null ? (int) ams_query_value('MovementId') : null,
        'AssetId' => ams_query_value('AssetId') !== null ? (int) ams_query_value('AssetId') : null,
        'UserId' => ams_query_value('UserId') !== null ? (int) ams_query_value('UserId') : null,
        'FromLocationId' => ams_query_value('FromLocationId') !== null ? (int) ams_query_value('FromLocationId') : null,
        'ToLocationId' => ams_query_value('ToLocationId') !== null ? (int) ams_query_value('ToLocationId') : null,
        'DateFrom' => ams_query_value('DateFrom'),
        'DateTo' => ams_query_value('DateTo'),
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]],
    'depreciation-runs' => ['procedure' => 'PRC_AUDIT_RPT_DEPRECIATION_RUNS', 'params' => [
        'AuditAction' => ams_audit_action_query_value(),
        'RunId' => ams_query_value('RunId') !== null ? (int) ams_query_value('RunId') : null,
        'RunById' => ams_query_value('RunById') !== null ? (int) ams_query_value('RunById') : null,
        'AuditedById' => ams_query_value('AuditedById') !== null ? (int) ams_query_value('AuditedById') : null,
        'PeriodFrom' => ams_query_value('PeriodFrom'),
        'PeriodTo' => ams_query_value('PeriodTo'),
        'DateFrom' => ams_query_value('DateFrom'),
        'DateTo' => ams_query_value('DateTo'),
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]],
    'depreciation-entries' => ['procedure' => 'PRC_AUDIT_RPT_DEPRECIATION_ENTRIES', 'params' => [
        'AuditAction' => ams_audit_action_query_value(),
        'EntryId' => ams_query_value('EntryId') !== null ? (int) ams_query_value('EntryId') : null,
        'RunId' => ams_query_value('RunId') !== null ? (int) ams_query_value('RunId') : null,
        'AssetId' => ams_query_value('AssetId') !== null ? (int) ams_query_value('AssetId') : null,
        'UserId' => ams_query_value('UserId') !== null ? (int) ams_query_value('UserId') : null,
        'DateFrom' => ams_query_value('DateFrom'),
        'DateTo' => ams_query_value('DateTo'),
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]],
    'verification-drive' => ['procedure' => 'PRC_AUDIT_RPT_VERIFICATION_DRIVE', 'params' => [
        'AuditAction' => ams_audit_action_query_value(),
        'DriveId' => ams_query_value('DriveId') !== null ? (int) ams_query_value('DriveId') : null,
        'LocationId' => ams_query_value('LocationId') !== null ? (int) ams_query_value('LocationId') : null,
        'ProcessOwnerId' => ams_query_value('ProcessOwnerId') !== null ? (int) ams_query_value('ProcessOwnerId') : null,
        'DriveStatusId' => ams_query_value('DriveStatusId') !== null ? (int) ams_query_value('DriveStatusId') : null,
        'DateFrom' => ams_query_value('DateFrom'),
        'DateTo' => ams_query_value('DateTo'),
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]],
    'verification-lines' => ['procedure' => 'PRC_AUDIT_RPT_VERIFICATION_LINES', 'params' => [
        'AuditAction' => ams_audit_action_query_value(),
        'LineId' => ams_query_value('LineId') !== null ? (int) ams_query_value('LineId') : null,
        'DriveId' => ams_query_value('DriveId') !== null ? (int) ams_query_value('DriveId') : null,
        'AssetId' => ams_query_value('AssetId') !== null ? (int) ams_query_value('AssetId') : null,
        'VerifiedById' => ams_query_value('VerifiedById') !== null ? (int) ams_query_value('VerifiedById') : null,
        'DateFrom' => ams_query_value('DateFrom'),
        'DateTo' => ams_query_value('DateTo'),
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]],
    'unregistered-reports' => ['procedure' => 'PRC_AUDIT_RPT_UNREGISTERED_REPORTS', 'params' => [
        'AuditAction' => ams_audit_action_query_value(),
        'ReportId' => ams_query_value('ReportId') !== null ? (int) ams_query_value('ReportId') : null,
        'LocationId' => ams_query_value('LocationId') !== null ? (int) ams_query_value('LocationId') : null,
        'ReportedById' => ams_query_value('ReportedById') !== null ? (int) ams_query_value('ReportedById') : null,
        'ReportStatusId' => ams_query_value('ReportStatusId') !== null ? (int) ams_query_value('ReportStatusId') : null,
        'ResolutionStatusId' => ams_query_value('ResolutionStatusId') !== null ? (int) ams_query_value('ResolutionStatusId') : null,
        'DateFrom' => ams_query_value('DateFrom'),
        'DateTo' => ams_query_value('DateTo'),
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]],
    'unregistered-report-attachments' => ['procedure' => 'PRC_AUDIT_RPT_UNREGISTERED_REPORT_ATTACHMENTS', 'params' => [
        'AuditAction' => ams_audit_action_query_value(),
        'ReportId' => ams_query_value('ReportId') !== null ? (int) ams_query_value('ReportId') : null,
        'AttachmentId' => ams_query_value('AttachmentId') !== null ? (int) ams_query_value('AttachmentId') : null,
        'UserId' => ams_query_value('UserId') !== null ? (int) ams_query_value('UserId') : null,
        'DateFrom' => ams_query_value('DateFrom'),
        'DateTo' => ams_query_value('DateTo'),
        'Page' => (int) ams_query_value('Page', 1),
        'PageSize' => (int) ams_query_value('PageSize', 200),
    ]],
];

if (isset($auditActions[$action]) && $method === 'GET') {
    $config = $auditActions[$action];
    ams_success(ams_db_exec($config['procedure'], $config['params']));
}

ams_error('Route not found.', 404);

