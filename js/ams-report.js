(function () {
    const LABEL_PARAM_MAP = {
        'Location': 'LocationId',
        'Asset Group': 'AssetGroupId',
        'Asset Type': 'AssetTypeId',
        'Status': 'StatusId',
        'Assets Status': 'StatusFilter',
        'Created From': 'AsOfDateFrom',
        'Created To': 'AsOfDateTo',
        'From Date': 'DateFrom',
        'To Date': 'DateTo',
        'Date From': 'DateFrom',
        'Date To': 'DateTo',
        'Custodian': 'CustodianId',
        'Owner': 'OwnerId',
        'Show only deleted': 'ShowOnlyDeleted',
        'Include deleted': 'ShowOnlyDeleted',
        'Vendor': 'VendorId',
        'Period Start': 'PeriodStart',
        'Period End': 'PeriodEnd',
        'Run ID': 'RunId',
        'Run Id': 'RunId',
        'Drive Id': 'DriveId',
        'Drive Status': 'DriveStatusId',
        'Asset ID': 'AssetId',
        'Asset Id': 'AssetId',
        'Asset Code': 'AssetCode',
        'From Location': 'FromLocationId',
        'To Location': 'ToLocationId',
        'Movement Type': 'MovementTypeId',
        'Purchase Date From': 'PurchaseDateFrom',
        'Purchase Date To': 'PurchaseDateTo',
        'Report Status': 'ReportStatusId',
        'Resolution Status': 'ResolutionStatusId',
        'Reported Date From': 'ReportedDateFrom',
        'Reported Date To': 'ReportedDateTo',
        'As Of Date': 'AsOfDate',
        'User': 'UserId',
        'Action By': 'UserId',
        'Action Type': 'AuditAction',
        'Audit Action': 'AuditAction',
        'Attachment ID': 'AttachmentId',
        'Attachment Id': 'AttachmentId',
        'Movement ID': 'MovementId',
        'Movement Id': 'MovementId',
        'Line ID': 'LineId',
        'Line Id': 'LineId'
    };

    let reportControls = {};
    let isAudit = window.location.pathname.includes('/audit-trail/');
    let reportName = window.location.pathname.split('/').pop().replace('.html', '');

    function camelCaseToTitle(camelCase) {
        let result = camelCase.replace(/([A-Z])/g, " $1");
        return result.charAt(0).toUpperCase() + result.slice(1).trim();
    }

    async function loadReportDropdowns() {
        const selects = document.querySelectorAll('.search-panel select');
        for (const select of selects) {
            const param = select.dataset.param;
            if (!param) continue;

            try {
                if (['LocationId', 'FromLocationId', 'ToLocationId'].includes(param)) {
                    AMS_API.get('api/lookups/locations-dropdown', { IncludeHeader: 1, HeaderVal: 'All Locations' })
                        .then(res => amsPopulateOptions(select, res.data || [], 'Id', 'Val', 'All Locations'));
                } else if (param === 'AssetGroupId') {
                    amsLoadEntity(select, 5, { includeHeader: 1, headerVal: 'All Asset Groups' });
                } else if (param === 'CustodianId') {
                    amsLoadEntity(select, 4, { includeHeader: 1, headerVal: 'All Custodians' });
                } else if (param === 'OwnerId') {
                    amsLoadEntity(select, 3, { includeHeader: 1, headerVal: 'All Owners' });
                } else if (param === 'VendorId') {
                    amsLoadEntity(select, 2, { includeHeader: 1, headerVal: 'All Vendors' });
                } else if (param === 'AssetTypeId') {
                    amsLoadLookup(select, window.AMS_LOOKUPS.ASSET_TYPE, { uiMode: 2, headerText: 'All Asset Types' });
                } else if (param === 'StatusId') {
                    amsLoadLookup(select, window.AMS_LOOKUPS.ASSET_STATUS, { uiMode: 2, headerText: 'All Statuses' });
                } else if (param === 'MovementTypeId') {
                    amsLoadLookup(select, window.AMS_LOOKUPS.MOVEMENT_TYPE, { uiMode: 2, headerText: 'All Movement Types' });
                } else if (param === 'DriveStatusId') {
                    amsLoadLookup(select, window.AMS_LOOKUPS.DRIVE_STATUS, { uiMode: 2, headerText: 'All Drive Statuses' });
                } else if (param === 'ReportStatusId') {
                    amsLoadLookup(select, window.AMS_LOOKUPS.REPORT_STATUS, { uiMode: 2, headerText: 'All Report Status' });
                } else if (param === 'ResolutionStatusId') {
                    amsLoadLookup(select, window.AMS_LOOKUPS.RESOLUTION_STATUS, { uiMode: 2, headerText: 'All Resolution Status' });
                } else if (param === 'UserId') {
                    AMS_API.get('api/users', { PageSize: 500 }).then(res => amsPopulateOptions(select, res.data || [], 'UserId', 'DisplayName', 'All Users'));
                } else if (param === 'AuditAction') {
                    AMS_API.get('api/audit/actions', { UiMode: 2, HeaderText: 'All Actions' }).then(res => amsPopulateOptions(select, res.data || [], 'Value', 'Text', 'All Actions'));
                }
            } catch (e) {
                console.warn('Failed to load dropdown for ' + param, e);
            }
        }
    }

    window.searchReport = async function searchReport() {
        const params = { Page: 1, PageSize: 500 };
        for (const [param, el] of Object.entries(reportControls)) {
            if (el.type === 'checkbox') {
                params[param] = el.checked ? 1 : 0;
            } else {
                params[param] = el.value || '';
            }
        }

        const tbody = document.querySelector('.table-wrapper tbody') || document.querySelector('tbody');
        const thead = document.querySelector('.table-wrapper thead') || document.querySelector('thead');
        const emptyStateSmall = document.querySelector('.empty-state-small');
        
        if (tbody) tbody.innerHTML = '<tr><td colspan="30" class="text-center" style="padding:40px;"><i class="fa-solid fa-spinner fa-spin"></i> Loading...</td></tr>';

        try {
            const apiEndpoint = isAudit ? `api/audit/${reportName}` : `api/report/${reportName}`;
            const res = await AMS_API.get(apiEndpoint, params);
            const rows = amsGetRows(res);

            if (!rows.length) {
                if (tbody) tbody.innerHTML = '<tr><td colspan="30" class="empty-state" style="padding:40px;">No records found.</td></tr>';
                if (emptyStateSmall) emptyStateSmall.textContent = '0 records found.';
                return;
            }

            // Dynamic columns based on first row
            const keys = Object.keys(rows[0]).filter(k => k !== 'TotalCount');
            
            if (thead) {
                thead.innerHTML = `<tr>${keys.map(k => `<th>${escapeHtml(camelCaseToTitle(k))}</th>`).join('')}</tr>`;
            }

            if (tbody) {
                tbody.innerHTML = rows.map(row => {
                    return `<tr>${keys.map(k => {
                        let val = row[k];
                        if (typeof val === 'boolean' || val === 1 || val === 0) {
                            if (k.toLowerCase().startsWith('is') || k.toLowerCase().startsWith('has') || k.toLowerCase().endsWith('deleted')) {
                                val = amsBadge((val || val===1) ? 'Yes' : 'No', (val || val===1) ? 'danger' : 'success');
                                if (k !== 'IsDeleted' && k !== 'Deleted') val = amsBadge((val || val===1) ? 'Yes' : 'No', (val || val===1) ? 'success' : 'danger');
                                return `<td>${val}</td>`;
                            }
                        }
                        if (k.toLowerCase().includes('date') || k.toLowerCase().includes('on')) {
                            const d = new Date(val);
                            if (val && !isNaN(d.getTime())) val = d.toLocaleString();
                        }
                        if (val === null || val === undefined) val = '-';
                        return `<td>${val === '-' ? '-' : escapeHtml(val)}</td>`;
                    }).join('')}</tr>`;
                }).join('');
            }

            const total = amsGetTotalCount(res, rows);
            if (emptyStateSmall) emptyStateSmall.textContent = `Showing ${rows.length} of ${total} records.`;

        } catch (e) {
            if (tbody) tbody.innerHTML = `<tr><td colspan="30" class="empty-state text-danger" style="padding:40px;">Failed to load data: ${escapeHtml(e.message)}</td></tr>`;
        }
    };

    window.clearReportFilters = function clearReportFilters() {
        for (const [param, el] of Object.entries(reportControls)) {
            if (el.type === 'checkbox') el.checked = false;
            else if (el.tagName === 'SELECT') el.selectedIndex = 0;
            else el.value = '';
        }
        searchReport();
    };

    document.addEventListener('DOMContentLoaded', () => {
        document.querySelectorAll('.form-group').forEach(group => {
            const labelEl = group.querySelector('label');
            const inputEl = group.querySelector('select, input:not([type="checkbox"])') || group.querySelector('label input[type="checkbox"]');
            
            if (!labelEl || !inputEl) return;
            
            let labelText = labelEl.textContent.trim().replace('*', '').trim();
            if (inputEl.type === 'checkbox' && !labelText) {
                labelText = labelEl.parentElement.textContent.trim();
            }

            const param = LABEL_PARAM_MAP[labelText];
            if (param) {
                inputEl.dataset.param = param;
                reportControls[param] = inputEl;
            }
        });

        // Attach events to buttons
        const searchBtns = Array.from(document.querySelectorAll('button')).filter(b => b.textContent.includes('Search'));
        const clearBtns = Array.from(document.querySelectorAll('button')).filter(b => b.textContent.includes('Clear'));
        const exportBtns = Array.from(document.querySelectorAll('button')).filter(b => b.textContent.includes('Export CSV') || b.textContent.includes('Export Excel'));
        
        searchBtns.forEach(b => b.onclick = searchReport);
        clearBtns.forEach(b => b.onclick = clearReportFilters);
        exportBtns.forEach(b => b.onclick = exportCSV);

        loadReportDropdowns().then(() => searchReport());
    });
    
    window.exportCSV = async function exportCSV() {
        const params = { Page: 1, PageSize: 50000 };
        for (const [param, el] of Object.entries(reportControls)) {
            params[param] = el.type === 'checkbox' ? (el.checked ? 1 : 0) : (el.value || '');
        }

        try {
            const apiEndpoint = isAudit ? `api/audit/${reportName}` : `api/report/${reportName}`;
            const res = await AMS_API.get(apiEndpoint, params);
            const rows = amsGetRows(res);
            if (!rows.length) {
                showToast('No data to export', 'warning');
                return;
            }

            const keys = Object.keys(rows[0]).filter(k => k !== 'TotalCount');
            const csvRows = [];
            
            // Header
            csvRows.push(keys.map(k => `"${camelCaseToTitle(k).replace(/"/g, '""')}"`).join(','));
            
            // Data
            rows.forEach(row => {
                csvRows.push(keys.map(k => {
                    let val = row[k];
                    if (val === null || val === undefined) val = '';
                    val = String(val).replace(/"/g, '""');
                    return `"${val}"`;
                }).join(','));
            });

            const csvContent = csvRows.join('\n');
            const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
            const url = URL.createObjectURL(blob);
            const link = document.createElement("a");
            link.setAttribute("href", url);
            link.setAttribute("download", `${reportName}_${new Date().toISOString().split('T')[0]}.csv`);
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
        } catch(e) {
            showToast('Failed to export CSV: ' + e.message, 'error');
        }
    };
})();
