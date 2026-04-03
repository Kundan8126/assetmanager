(() => {
    const SIDEBAR_STORAGE_KEY = 'ams.sidebar.collapsed';

    function syncDocumentSidebarState(collapsed) {
        if (collapsed) {
            document.documentElement.setAttribute('data-sidebar-collapsed', '1');
            return;
        }

        document.documentElement.removeAttribute('data-sidebar-collapsed');
    }

    function normalizePath(pathname) {
        let normalized = pathname || '/';
        normalized = normalized.replace(/\\/g, '/');

        if (normalized.length > 1 && normalized.endsWith('/')) {
            normalized = normalized.slice(0, -1);
        }

        return normalized.toLowerCase();
    }

    function setSidebarCollapsed(sidebar, collapsed) {
        if (!sidebar) return;

        sidebar.classList.toggle('collapsed', collapsed);
        syncDocumentSidebarState(collapsed);

        try {
            localStorage.setItem(SIDEBAR_STORAGE_KEY, collapsed ? '1' : '0');
        } catch (error) {
            console.warn('Unable to persist sidebar state.', error);
        }
    }

    function getSavedSidebarState() {
        if (document.documentElement.getAttribute('data-sidebar-collapsed') === '1') {
            return true;
        }

        try {
            return localStorage.getItem(SIDEBAR_STORAGE_KEY) === '1';
        } catch (error) {
            return false;
        }
    }

    function closeOtherSubmenus(currentItem) {
        document.querySelectorAll('.menu-item.has-submenu.open').forEach((item) => {
            if (item === currentItem) return;

            item.classList.remove('open');
            item.querySelector('.submenu')?.classList.remove('show');
        });
    }

    function openSubmenu(item, keepOthersOpen = false) {
        if (!item) return;

        if (!keepOthersOpen) {
            closeOtherSubmenus(item);
        }

        item.classList.add('open');
        item.querySelector('.submenu')?.classList.add('show');
    }

    function closeSubmenu(item) {
        if (!item) return;

        item.classList.remove('open');
        item.querySelector('.submenu')?.classList.remove('show');
    }

    function toggleSubmenu(item) {
        const isOpen = item.classList.contains('open');
        if (isOpen) {
            closeSubmenu(item);
            return;
        }

        openSubmenu(item);
    }

    function initSidebar() {
        const sidebar = document.getElementById('sidebar');
        const toggleButton = document.getElementById('sidebarToggle');

        if (!sidebar) return;

        setSidebarCollapsed(sidebar, getSavedSidebarState());

        toggleButton?.addEventListener('click', () => {
            const collapsed = !sidebar.classList.contains('collapsed');
            setSidebarCollapsed(sidebar, collapsed);
        });

        document.querySelectorAll('.menu-item.has-submenu > .menu-link').forEach((link) => {
            const item = link.closest('.menu-item.has-submenu');

            link.addEventListener('click', (event) => {
                event.preventDefault();

                if (sidebar.classList.contains('collapsed')) {
                    setSidebarCollapsed(sidebar, false);
                    openSubmenu(item);
                    return;
                }

                toggleSubmenu(item);
            });
        });

        document.querySelectorAll('.sidebar .menu-link').forEach((link) => {
            const label = link.querySelector('.menu-text')?.textContent?.trim() || link.textContent?.trim() || '';
            if (label) {
                link.setAttribute('data-tooltip', label);
                link.setAttribute('title', label);
            }
        });
    }

    function markActiveNavigation() {
        const currentPath = normalizePath(window.location.pathname);
        const menuLinks = document.querySelectorAll('.sidebar a[href]');

        let bestMatch = null;
        let bestLength = -1;

        menuLinks.forEach((link) => {
            const href = link.getAttribute('href');
            if (!href || href === '#') return;

            const resolved = new URL(href, window.location.href);
            const linkPath = normalizePath(resolved.pathname);
            const isMatch = linkPath === currentPath;

            link.classList.remove('active');

            if (isMatch && linkPath.length > bestLength) {
                bestMatch = link;
                bestLength = linkPath.length;
            }
        });

        if (!bestMatch) return;

        bestMatch.classList.add('active');

        const submenu = bestMatch.closest('.submenu');
        if (!submenu) return;

        submenu.classList.add('show');
        submenu.closest('.menu-item.has-submenu')?.classList.add('open');
    }

    function updateHeaderUser() {
        const userNameEl = document.getElementById('headerUserName');
        if (!userNameEl) return;

        try {
            const sessionRaw = localStorage.getItem('ams.session');
            if (!sessionRaw) return;

            const session = JSON.parse(sessionRaw);
            const name =
                session?.displayName ||
                session?.fullName ||
                session?.userName ||
                session?.username ||
                session?.name;

            if (name) {
                userNameEl.textContent = name;
            }
        } catch (error) {
            console.warn('Unable to read session user.', error);
        }
    }

    function resolveLoginUrl() {
        const appScript = document.querySelector('script[src*="js/app.js"]');

        if (appScript?.src) {
            return new URL('../pages/login.html', appScript.src).pathname;
        }

        return new URL('pages/login.html', window.location.href).pathname;
    }

    window.handleLogout = async function handleLogout(event) {
        event?.preventDefault();

        if (window.AMS_API?.logout) {
            try {
                await window.AMS_API.logout();
            } catch (error) {
                console.warn('Logout request failed.', error);
            }
        } else {
            try {
                localStorage.removeItem('ams.session');
            } catch (error) {
                console.warn('Unable to clear session.', error);
            }
        }

        window.location.href = resolveLoginUrl();
    };

    document.addEventListener('DOMContentLoaded', () => {
        initSidebar();
        markActiveNavigation();
        updateHeaderUser();
    });
})();
(() => {
    function pagePath() {
        return String(window.location.pathname || '').replace(/\\/g, '/').toLowerCase();
    }

    function getPanelControls(panel) {
        return Array.from(panel?.querySelectorAll('input, select') || []);
    }

    function getTableBody() {
        return document.querySelector('.table-wrapper tbody, .table-container tbody');
    }

    function getTableHeaders() {
        return Array.from(document.querySelectorAll('.table-wrapper thead th, .table-container thead th'));
    }

    function getSummaryEl() {
        return document.querySelector('.empty-state-small');
    }

    function getExportButton(panel) {
        return Array.from(panel?.querySelectorAll('button') || []).find((button) => /export\s*csv/i.test(button.textContent || ''));
    }

    function setEmptyState(tbody, colspan, message) {
        if (!tbody) return;
        tbody.innerHTML = `<tr><td colspan="${colspan}" class="empty-state" style="padding: 40px;">${escapeHtml(message)}</td></tr>`;
    }

    function setLoadingState(tbody, colspan) {
        if (!tbody) return;
        tbody.innerHTML = `<tr><td colspan="${colspan}" style="text-align:center; padding:24px;"><i class="fa-solid fa-spinner fa-spin"></i> Loading...</td></tr>`;
    }

    function updateSummary(rows, fallbackText = 'Use filters and click Search to load data.') {
        const summary = getSummaryEl();
        if (!summary) return;
        summary.textContent = rows ? `${rows.length} row(s) loaded.` : fallbackText;
    }

    function initSearchPanelCollapse() {
        const collapseBtn = document.getElementById('collapseBtn');
        const panel = document.getElementById('filterPanel');
        if (!collapseBtn || !panel) return;

        const storageKey = `ams.filterpanel.${pagePath()}`;

        function setCollapsed(collapsed) {
            panel.style.display = collapsed ? 'none' : '';
            collapseBtn.textContent = collapsed ? 'Expand' : 'Collapse';
            collapseBtn.setAttribute('aria-expanded', collapsed ? 'false' : 'true');
            try {
                sessionStorage.setItem(storageKey, collapsed ? '1' : '0');
            } catch (error) {}
        }

        let savedCollapsed = false;
        try {
            savedCollapsed = sessionStorage.getItem(storageKey) === '1';
        } catch (error) {}

        setCollapsed(savedCollapsed);

        collapseBtn.addEventListener('click', (event) => {
            event.preventDefault();
            setCollapsed(panel.style.display !== 'none');
        });
    }

    function fillSelect(select, rows, valueKey, textKey, placeholder) {
        if (!select || !window.amsPopulateOptions) return;
        amsPopulateOptions(select, rows || [], valueKey, textKey, placeholder);
    }

    const cache = {};

    function cached(key, factory) {
        if (!cache[key]) {
            cache[key] = factory();
        }
        return cache[key];
    }

    function loadUsers() {
        return cached('users', async () => (await AMS_API.get('api/users', { IncludeInactive: 1, Page: 1, PageSize: 200 })).data || []);
    }

    function loadVendors() {
        return cached('vendors', async () => (await AMS_API.get('api/vendors', { IncludeInactive: 1, Page: 1, PageSize: 200 })).data || []);
    }

    function loadCustodians() {
        return cached('custodians', async () => (await AMS_API.get('api/custodians', { IncludeInactive: 1, Page: 1, PageSize: 200 })).data || []);
    }

    function loadOwners() {
        return cached('owners', async () => (await AMS_API.get('api/ownerships', { IncludeInactive: 1, Page: 1, PageSize: 200 })).data || []);
    }

    function loadLocations(header = 'All Locations') {
        return AMS_API.get('api/lookups/locations-dropdown', { IncludeHeader: 1, HeaderVal: header }).then((res) => res.data || []);
    }

    function loadLookup(id, headerText) {
        return AMS_API.get('api/lookups', { LUMasterId: id, UiMode: 2, HeaderText: headerText }).then((res) => res.data || []);
    }

    function loadAssetGroups(headerText) {
        return AMS_API.get('api/entities/dropdown', { EntityId: 5, IncludeHeader: 1, HeaderVal: headerText || 'All Groups' }).then((res) => res.data || []);
    }

    function loadVerificationDrives() {
        return AMS_API.get('api/verification/drives', { Page: 1, PageSize: 200 }).then((res) => res.data || []);
    }

    function loadAuditActions(headerText = 'All') {
        return AMS_API.get('api/?module=audit&action=actions', { UiMode: 1, HeaderText: headerText }).then((res) => res.data || []);
    }

    function formatAuditAction(value) {
        const normalized = String(value || '').trim().toUpperCase();
        const labels = { I: 'Add', U: 'Update', D: 'Delete', S: 'Snapshot' };
        return labels[normalized] || normalized || '-';
    }

    function formatDateOnlyValue(value) {
        if (!value) return '-';
        const text = String(value).trim();
        const direct = text.match(/^(\d{4}-\d{2}-\d{2})/);
        if (direct) return direct[1];
        const date = new Date(value);
        if (Number.isNaN(date.getTime())) return text;
        const yyyy = date.getFullYear();
        const mm = String(date.getMonth() + 1).padStart(2, '0');
        const dd = String(date.getDate()).padStart(2, '0');
        return `${yyyy}-${mm}-${dd}`;
    }

    function renderTable(config, rows) {
        const tbody = getTableBody();
        if (!tbody) return;
        if (!rows.length) {
            setEmptyState(tbody, config.colspan, 'No data found.');
            updateSummary([]);
            return;
        }
        tbody.innerHTML = rows.map(config.renderRow).join('');
        updateSummary(rows);
    }

    function csvEscape(value) {
        const normalized = String(value ?? '').replace(/\r?\n|\r/g, ' ').trim();
        return `"${normalized.replace(/"/g, '""')}"`;
    }

    function rowToCellValues(config, row) {
        const template = document.createElement('tbody');
        template.innerHTML = config.renderRow(row);
        return Array.from(template.querySelectorAll('td')).map((cell) => cell.textContent || '');
    }

    function downloadCsv(filename, headers, rows) {
        const csvLines = [
            headers.map(csvEscape).join(','),
            ...rows.map((row) => row.map(csvEscape).join(',')),
        ];
        const blob = new Blob(['\uFEFF' + csvLines.join('\r\n')], { type: 'text/csv;charset=utf-8;' });
        const url = URL.createObjectURL(blob);
        const link = document.createElement('a');
        link.href = url;
        link.download = filename;
        document.body.appendChild(link);
        link.click();
        link.remove();
        URL.revokeObjectURL(url);
    }

    function buildExportFilename() {
        const slug = pagePath().split('/').pop()?.replace(/\.html$/i, '') || 'export';
        const date = new Date().toISOString().slice(0, 10);
        return `${slug}-${date}.csv`;
    }

    async function fetchAllRows(config, controls) {
        const pageSize = 500;
        const firstParams = { ...config.getParams(controls), Page: 1, PageSize: pageSize };
        const firstResponse = await AMS_API.get(`api/?module=${config.module}&action=${config.action}`, firstParams);
        const firstRows = amsGetRows(firstResponse);
        const totalCount = amsGetTotalCount(firstResponse, firstRows);

        if (!firstRows.length) {
            return [];
        }

        const allRows = [...firstRows];
        const totalPages = totalCount > 0 ? Math.ceil(totalCount / pageSize) : null;

        if (totalPages && totalPages > 1) {
            for (let page = 2; page <= totalPages; page += 1) {
                const response = await AMS_API.get(`api/?module=${config.module}&action=${config.action}`, {
                    ...config.getParams(controls),
                    Page: page,
                    PageSize: pageSize,
                });
                allRows.push(...amsGetRows(response));
            }
            return allRows;
        }

        let nextPage = 2;
        while (firstRows.length === pageSize && allRows.length < 10000) {
            const response = await AMS_API.get(`api/?module=${config.module}&action=${config.action}`, {
                ...config.getParams(controls),
                Page: nextPage,
                PageSize: pageSize,
            });
            const rows = amsGetRows(response);
            if (!rows.length) break;
            allRows.push(...rows);
            if (rows.length < pageSize) break;
            nextPage += 1;
        }

        return allRows;
    }

    async function runConfig(config) {
        const panel = document.getElementById('filterPanel');
        const tbody = getTableBody();
        if (!panel || !tbody) return;
        const tableShell = tbody.closest('.table-wrapper, .table-container');
        let paginationEl = tableShell?.querySelector('.pagination');
        if (!paginationEl && tableShell) {
            paginationEl = document.createElement('div');
            paginationEl.className = 'pagination';
            tableShell.appendChild(paginationEl);
        }

        const controls = getPanelControls(panel);
        const searchBtn = panel.querySelector('.btn.btn-primary');
        const clearBtn = Array.from(panel.querySelectorAll('.btn.btn-outline')).find((btn) => /clear/i.test(btn.textContent || ''));
        const exportBtn = getExportButton(panel);
        const pager = window.amsCreatePagination?.({
            container: paginationEl,
            pageSize: config.defaultPageSize || 10,
            initialMessage: 'Use filters and click Search to load data.',
            onChange: ({ page, pageSize }) => load(page, pageSize),
        });

        if (config.init) {
            await config.init(controls);
        }

        const load = async (page = pager?.page || 1, pageSize = pager?.pageSize || config.defaultPageSize || 10) => {
            setLoadingState(tbody, config.colspan);
            pager?.setLoading('Loading...');
            try {
                const params = {
                    ...config.getParams(controls),
                    Page: page,
                    PageSize: pageSize,
                };
                const res = await AMS_API.get(`api/?module=${config.module}&action=${config.action}`, params);
                const rows = amsGetRows(res);
                renderTable(config, rows);
                pager?.update({
                    page,
                    pageSize,
                    totalCount: amsGetTotalCount(res, rows),
                    loadedCount: rows.length,
                });
            } catch (error) {
                setEmptyState(tbody, config.colspan, error.message || 'Unable to load data.');
                updateSummary(null, error.message || 'Unable to load data.');
                pager?.update({ page, pageSize, totalCount: 0, loadedCount: 0, message: error.message || 'Unable to load data.' });
            }
        };

        searchBtn?.addEventListener('click', (event) => {
            event.preventDefault();
            load(1, pager?.pageSize || config.defaultPageSize || 10);
        });

        clearBtn?.addEventListener('click', (event) => {
            event.preventDefault();
            controls.forEach((control) => {
                if (control.tagName === 'SELECT') {
                    control.selectedIndex = 0;
                } else if (control.type === 'checkbox') {
                    control.checked = false;
                } else {
                    control.value = '';
                }
            });
            load(1, pager?.pageSize || config.defaultPageSize || 10);
        });

        exportBtn?.addEventListener('click', async (event) => {
            event.preventDefault();
            const originalLabel = exportBtn.textContent;
            exportBtn.disabled = true;
            exportBtn.textContent = 'Exporting...';

            try {
                const rows = await fetchAllRows(config, controls);
                if (!rows.length) {
                    showToast('No data available to export.', 'error');
                    return;
                }

                const headers = getTableHeaders().map((header) => (header.textContent || '').trim()).filter(Boolean);
                const csvRows = rows.map((row) => rowToCellValues(config, row));
                downloadCsv(buildExportFilename(), headers, csvRows);
                showToast(`Exported ${rows.length} row(s) to CSV.`);
            } catch (error) {
                showToast(error.message || 'Unable to export CSV.', 'error');
            } finally {
                exportBtn.disabled = false;
                exportBtn.textContent = originalLabel;
            }
        });

        await load(1, pager?.pageSize || config.defaultPageSize || 10);
    }

    const configs = {
        '/pages/reports/fixed-asset-register.html': {
            module: 'report', action: 'fixed-asset-register', colspan: 9,
            init: async ([location, group, type, status, , , custodian, owner]) => {
                fillSelect(location, await loadLocations(), 'Id', 'Val', 'All Locations');
                fillSelect(group, await loadAssetGroups('All Groups'), 'Id', 'Val', 'All');
                fillSelect(type, await loadLookup(AMS_LOOKUPS.ASSET_TYPE, 'All Asset Types'), 'Value', 'Text', 'All Asset Types');
                fillSelect(status, await loadLookup(AMS_LOOKUPS.ASSET_STATUS, 'All Statuses'), 'Value', 'Text', 'All Statuses');
                fillSelect(custodian, await loadCustodians(), 'CustodianId', 'CustodianName', 'All');
                fillSelect(owner, await loadOwners(), 'OwnerId', 'OwnerName', 'All');
            },
            getParams: ([location, group, type, status, from, to, custodian, owner, deleted]) => ({
                LocationId: location.value,
                AssetGroupId: group.value,
                AssetTypeId: type.value,
                StatusId: status.value,
                AsOfDateFrom: from.value,
                AsOfDateTo: to.value,
                CustodianId: custodian.value,
                OwnerId: owner.value,
                ShowOnlyDeleted: deleted.checked ? 1 : 0,
                Page: 1,
                PageSize: 200,
            }),
            renderRow: (row) => `<tr><td>${escapeHtml(row.AssetCode || '')}</td><td>${escapeHtml(row.AssetName || '')}</td><td>${escapeHtml(row.AssetGroup || '-')}</td><td>${escapeHtml(row.AssetType || '-')}</td><td>${escapeHtml(row.AlertStatus || row.CurrentStatus || '-')}</td><td>${escapeHtml(row.Location || row.LocationName || '-')}</td><td>${escapeHtml(row.CustodianName || '-')}</td><td>${escapeHtml(row.OwnerName || '-')}</td><td>${amsBool(row.IsDeleted) ? 'Yes' : 'No'}</td></tr>`,
        },
        '/pages/reports/depreciation-summary.html': {
            module: 'report', action: 'depreciation-summary', colspan: 6,
            init: async ([group]) => fillSelect(group, await loadAssetGroups('All'), 'Id', 'Val', 'All'),
            getParams: ([group, start, end]) => ({ AssetGroupId: group.value, PeriodStart: start.value, PeriodEnd: end.value, Page: 1, PageSize: 200 }),
            renderRow: (row) => `<tr><td>${escapeHtml(String(row.RunId || ''))}</td><td>${escapeHtml(row.AssetGroup || '-')}</td><td>${escapeHtml(formatDate(row.PeriodStart))}</td><td>${escapeHtml(formatDate(row.PeriodEnd))}</td><td>${escapeHtml(String(row.TotalDepreciation ?? 0))}</td><td>${escapeHtml(String(row.AssetCount ?? 0))}</td></tr>`,
        },
        '/pages/reports/depreciation-run-detail.html': {
            module: 'report', action: 'depreciation-run-detail', colspan: 9,
            getParams: ([runId, search]) => ({ RunId: runId.value, Search: search.value, Page: 1, PageSize: 200 }),
            renderRow: (row) => `<tr><td>${escapeHtml(String(row.EntryId || ''))}</td><td>${escapeHtml(String(row.RunId || ''))}</td><td>${escapeHtml(row.AssetCode || '')}</td><td>${escapeHtml(row.AssetName || '')}</td><td>${escapeHtml(row.DepreciationMethod || '-')}</td><td>${escapeHtml(String(row.DepreciationRateAnnual ?? '-'))}</td><td>${escapeHtml(String(row.OpeningNetValue ?? 0))}</td><td>${escapeHtml(String(row.DepreciationExpense ?? 0))}</td><td>${escapeHtml(String(row.ClosingNetValue ?? 0))}</td></tr>`,
        },
        '/pages/reports/asset-movement-history.html': {
            module: 'report', action: 'asset-movement-history', colspan: 6,
            init: async ([, , fromLocation, toLocation, movementType]) => {
                fillSelect(fromLocation, await loadLocations('All'), 'Id', 'Val', 'All');
                fillSelect(toLocation, await loadLocations('All'), 'Id', 'Val', 'All');
                fillSelect(movementType, await loadLookup(AMS_LOOKUPS.MOVEMENT_TYPE, 'All Movement Type'), 'Value', 'Text', 'All Movement Type');
            },
            getParams: ([assetId, assetCode, fromLocation, toLocation, movementType, dateFrom, dateTo]) => ({
                AssetId: assetId.value,
                AssetCode: assetCode.value,
                FromLocationId: fromLocation.value,
                ToLocationId: toLocation.value,
                MovementTypeId: movementType.value,
                DateFrom: dateFrom.value,
                DateTo: dateTo.value,
                Page: 1,
                PageSize: 200,
            }),
            renderRow: (row) => `<tr><td>${escapeHtml(String(row.MovementId || ''))}</td><td>${escapeHtml(((row.AssetCode || '') + ((row.AssetCode && row.AssetName) ? ' - ' : '') + (row.AssetName || '')) || ('Asset #' + String(row.AssetId || '-')))}</td><td>${escapeHtml(row.MovementType || '-')}</td><td>${escapeHtml(formatDateOnlyValue(row.MovedOn))}</td><td>${escapeHtml((row.FromLocation || '-') + ' -> ' + (row.ToLocation || '-'))}</td><td>${escapeHtml(row.RefNo || '-')}</td></tr>`,
        },
        '/pages/reports/asset-verification-summary.html': {
            module: 'report', action: 'asset-verification-summary', colspan: 8,
            init: async ([driveId, location, status]) => {
                fillSelect(driveId, await loadVerificationDrives().then((rows) => rows.map((row) => ({ Value: row.DriveId, Text: row.DriveName }))), 'Value', 'Text', 'All');
                fillSelect(location, await loadLocations('All'), 'Id', 'Val', 'All');
                fillSelect(status, await loadLookup(AMS_LOOKUPS.DRIVE_STATUS, 'All'), 'Value', 'Text', 'All');
            },
            getParams: ([driveId, location, status, dateFrom, dateTo]) => ({ DriveId: driveId.value, LocationId: location.value, DriveStatusId: status.value, DateFrom: dateFrom.value, DateTo: dateTo.value, Page: 1, PageSize: 200 }),
            renderRow: (row) => `<tr><td>${escapeHtml(String(row.DriveId || ''))}</td><td>${escapeHtml(row.DriveName || '-')}</td><td>${escapeHtml(row.LocationName || '-')}</td><td>${escapeHtml(String(row.DriveStatusId || '-'))}</td><td>${escapeHtml(formatDate(row.VerificationStartDate))}</td><td>${escapeHtml(formatDate(row.VerificationEndDate))}</td><td>${escapeHtml(String(row.TotalLines ?? 0))}</td><td>${escapeHtml(String(row.VerifiedCount ?? 0))}</td></tr>`,
        },
        '/pages/reports/unregistered-asset-report.html': {
            module: 'report', action: 'unregistered-assets', colspan: 8,
            init: async ([location, reportStatus, resolutionStatus]) => {
                fillSelect(location, await loadLocations('All'), 'Id', 'Val', 'All');
                fillSelect(reportStatus, await loadLookup(AMS_LOOKUPS.REPORT_STATUS, 'All'), 'Value', 'Text', 'All');
                fillSelect(resolutionStatus, await loadLookup(AMS_LOOKUPS.RESOLUTION_STATUS, 'All'), 'Value', 'Text', 'All');
            },
            getParams: ([location, reportStatus, resolutionStatus, dateFrom, dateTo]) => ({ LocationId: location.value, ReportStatusId: reportStatus.value, ResolutionStatusId: resolutionStatus.value, ReportedDateFrom: dateFrom.value, ReportedDateTo: dateTo.value, Page: 1, PageSize: 200 }),
            renderRow: (row) => `<tr><td>${escapeHtml(String(row.ReportId || ''))}</td><td>${escapeHtml(row.LocationName || '-')}</td><td>${escapeHtml(row.ObservedName || '-')}</td><td>${escapeHtml(row.ReportStatus || '-')}</td><td>${escapeHtml(row.ResolutionStatus || '-')}</td><td>${escapeHtml(row.ReportedOn || '-')}</td><td>${escapeHtml(row.ReportedBy || '-')}</td><td>${escapeHtml(row.ResolvedBy || '-')}</td></tr>`,
        },
        '/pages/reports/asset-by-location.html': {
            module: 'report', action: 'asset-by-location', colspan: 6,
            init: async ([location, , , group, status]) => {
                fillSelect(location, await loadLocations('All'), 'Id', 'Val', 'All');
                fillSelect(group, await loadAssetGroups('All'), 'Id', 'Val', 'All');
                fillSelect(status, await loadLookup(AMS_LOOKUPS.ASSET_STATUS, 'All'), 'Value', 'Text', 'All');
            },
            getParams: ([location, from, to, group, status]) => ({ LocationId: location.value, AsOfDateFrom: from.value, AsOfDateTo: to.value, AssetGroupId: group.value, StatusId: status.value, Page: 1, PageSize: 200 }),
            renderRow: (row) => `<tr><td>${escapeHtml(row.LocationCode || '')}</td><td>${escapeHtml(row.LocationName || '')}</td><td>${escapeHtml(row.LocationHierarchy || '-')}</td><td>${escapeHtml(String(row.AssetCount ?? 0))}</td><td>${escapeHtml(String(row.TotalGrossBookValue ?? 0))}</td><td>${escapeHtml(String(row.TotalClosingNetValue ?? 0))}</td></tr>`,
        },
        '/pages/reports/asset-by-custodian.html': {
            module: 'report', action: 'asset-by-custodian', colspan: 6,
            init: async ([custodian, location, status]) => {
                fillSelect(custodian, await loadCustodians(), 'CustodianId', 'CustodianName', 'All');
                fillSelect(location, await loadLocations('All'), 'Id', 'Val', 'All');
                fillSelect(status, await loadLookup(AMS_LOOKUPS.ASSET_STATUS, 'All'), 'Value', 'Text', 'All');
            },
            getParams: ([custodian, location, status]) => ({ CustodianId: custodian.value, LocationId: location.value, StatusId: status.value, Page: 1, PageSize: 200 }),
            renderRow: (row) => `<tr><td>${escapeHtml(row.CustodianCode || '')}</td><td>${escapeHtml(row.CustodianName || '')}</td><td>${escapeHtml(row.LocationName || '-')}</td><td>${escapeHtml(String(row.AssetCount ?? 0))}</td><td>${escapeHtml(String(row.TotalGrossBookValue ?? 0))}</td><td>${escapeHtml(String(row.TotalClosingNetValue ?? 0))}</td></tr>`,
        },
        '/pages/reports/asset-by-vendor.html': {
            module: 'report', action: 'asset-by-vendor', colspan: 7,
            init: async ([vendor]) => fillSelect(vendor, await loadVendors(), 'VendorId', 'VendorName', 'All'),
            getParams: ([vendor, from, to]) => ({ VendorId: vendor.value, PurchaseDateFrom: from.value, PurchaseDateTo: to.value, Page: 1, PageSize: 200 }),
            renderRow: (row) => `<tr><td>${escapeHtml(row.AssetCode || '')}</td><td>${escapeHtml(row.AssetName || '')}</td><td>${escapeHtml(row.AssetGroup || '-')}</td><td>${escapeHtml(row.AssetType || '-')}</td><td>${escapeHtml(row.AlertStatus || '-')}</td><td>${escapeHtml(row.Location || row.LocationName || '-')}</td><td>${escapeHtml(row.VendorName || '-')}</td></tr>`,
        },
        '/pages/reports/depreciation-run-due.html': {
            module: 'report', action: 'depreciation-run-due', colspan: 10,
            init: async ([, status, group]) => {
                fillSelect(status, [{ Value: 'ALL', Text: 'All' }, { Value: 'OVERDUE', Text: 'Overdue' }, { Value: 'DUE_SOON', Text: 'Due Soon' }], 'Value', 'Text', 'All');
                fillSelect(group, await loadAssetGroups('All Groups'), 'Id', 'Val', 'All Groups');
                const theadRow = document.querySelector('.table-wrapper thead tr');
                if (theadRow) {
                    theadRow.innerHTML = '<th>Status</th><th>Asset Code</th><th>Asset Name</th><th>Group</th><th>Location</th><th>Frequency</th><th>Next Due</th><th>Days</th><th>Last Run</th><th>Net Value</th>';
                }
            },
            getParams: ([asOfDate, status, group]) => ({ AsOfDate: asOfDate.value, StatusFilter: status.value || 'ALL', AssetGroupId: group.value, Page: 1, PageSize: 200 }),
            renderRow: (row) => `<tr><td>${escapeHtml(row.DueStatus || row.CurrentStatus || '-')}</td><td>${escapeHtml(row.AssetCode || '')}</td><td>${escapeHtml(row.AssetName || '')}</td><td>${escapeHtml(row.AssetGroup || '-')}</td><td>${escapeHtml(row.CurrentLocation || '-')}</td><td>${escapeHtml(String(row.DepreciationRunFrequency ?? '-'))}</td><td>${escapeHtml(formatDate(row.NextDepreciationRunDate) || '-')}</td><td>${escapeHtml(String(row.DaysUntilDue ?? '-'))}</td><td>${escapeHtml(formatDate(row.LastDepreciationRunDate) || '-')}</td><td>${escapeHtml(String(row.ClosingNetValue ?? 0))}</td></tr>`,
        },
        '/pages/reports/verification-drive-due.html': {
            module: 'report', action: 'verification-drive-due', colspan: 11,
            init: async ([, status, location, group]) => {
                fillSelect(status, [{ Value: 'ALL', Text: 'All' }, { Value: 'OVERDUE', Text: 'Overdue' }, { Value: 'DUE_SOON', Text: 'Due Soon' }], 'Value', 'Text', 'All');
                fillSelect(location, await loadLocations('All Locations'), 'Id', 'Val', 'All Locations');
                fillSelect(group, await loadAssetGroups('All Groups'), 'Id', 'Val', 'All Groups');
                const theadRow = document.querySelector('.table-wrapper thead tr');
                if (theadRow) {
                    theadRow.innerHTML = '<th>Status</th><th>Asset Code</th><th>Asset Name</th><th>Group</th><th>Location</th><th>Frequency</th><th>Next Due</th><th>Days</th><th>Last Verified</th><th>Verified By</th><th>Net Value</th>';
                }
            },
            getParams: ([asOfDate, status, location, group]) => ({ AsOfDate: asOfDate.value, StatusFilter: status.value || 'ALL', LocationId: location.value, AssetGroupId: group.value, Page: 1, PageSize: 200 }),
            renderRow: (row) => `<tr><td>${escapeHtml(row.DueStatus || row.CurrentStatus || '-')}</td><td>${escapeHtml(row.AssetCode || '')}</td><td>${escapeHtml(row.AssetName || '')}</td><td>${escapeHtml(row.AssetGroup || '-')}</td><td>${escapeHtml(row.CurrentLocation || '-')}</td><td>${escapeHtml(String(row.VerificationDriveFrequency ?? '-'))}</td><td>${escapeHtml(formatDate(row.NextVerificationDriveDate) || '-')}</td><td>${escapeHtml(String(row.DaysUntilDue ?? '-'))}</td><td>${escapeHtml(formatDate(row.LastVerifiedOn) || '-')}</td><td>${escapeHtml(row.LastVerifiedBy || '-')}</td><td>${escapeHtml(String(row.ClosingNetValue ?? 0))}</td></tr>`,
        },
        '/pages/audit-trail/asset-attachments-audit.html': {
            module: 'audit', action: 'asset-attachments', colspan: 10,
            init: async ([action, , , user]) => {
                fillSelect(action, await loadAuditActions('All'), 'Value', 'Text', 'All');
                fillSelect(user, await loadUsers(), 'UserId', 'FullName', 'All');
            },
            getParams: ([action, assetId, attachmentId, userId, dateFrom, dateTo]) => ({ AuditAction: action.value, AssetId: assetId.value, AttachmentId: attachmentId.value, UserId: userId.value, DateFrom: dateFrom.value, DateTo: dateTo.value, Page: 1, PageSize: 200 }),
            renderRow: (row) => `<tr><td>${escapeHtml(formatAuditAction(row.AuditAction))}</td><td>${escapeHtml(String(row.AuditId || ''))}</td><td>${escapeHtml(String(row.AttachmentId || ''))}</td><td>${escapeHtml(String(row.AssetId || ''))}</td><td>${escapeHtml(row.AssetCode || '-')}</td><td>${escapeHtml(row.OriginalFileName || '-')}</td><td>${escapeHtml(row.UploadedBy || '-')}</td><td>${escapeHtml(row.UploadedOn || '-')}</td><td>${escapeHtml(row.CreatedOn || '-')}</td><td>${escapeHtml(row.UpdatedOn || '-')}</td></tr>`,
        },
        '/pages/audit-trail/asset-movements-audit.html': {
            module: 'audit', action: 'asset-movements', colspan: 13,
            init: async ([action, , , user, fromLocation, toLocation]) => {
                fillSelect(action, await loadAuditActions('All'), 'Value', 'Text', 'All');
                fillSelect(user, await loadUsers(), 'UserId', 'FullName', 'All');
                fillSelect(fromLocation, await loadLocations('All'), 'Id', 'Val', 'All');
                fillSelect(toLocation, await loadLocations('All'), 'Id', 'Val', 'All');
            },
            getParams: ([action, movementId, assetId, userId, fromLocationId, toLocationId, dateFrom, dateTo]) => ({ AuditAction: action.value, MovementId: movementId.value, AssetId: assetId.value, UserId: userId.value, FromLocationId: fromLocationId.value, ToLocationId: toLocationId.value, DateFrom: dateFrom.value, DateTo: dateTo.value, Page: 1, PageSize: 200 }),
            renderRow: (row) => `<tr><td>${escapeHtml(formatAuditAction(row.AuditAction))}</td><td>${escapeHtml(String(row.AuditId || ''))}</td><td>${escapeHtml(row.AuditTimestamp || '-')}</td><td>${escapeHtml(row.AuditedBy || '-')}</td><td>${escapeHtml(String(row.MovementId || ''))}</td><td>${escapeHtml(String(row.AssetId || ''))}</td><td>${escapeHtml(row.AssetCode || '-')}</td><td>${escapeHtml(row.FromLocation || '-')}</td><td>${escapeHtml(row.ToLocation || '-')}</td><td>${escapeHtml(row.CreatedOn || '-')}</td><td>${escapeHtml(row.CreatedBy || '-')}</td><td>${escapeHtml(row.UpdatedOn || '-')}</td><td>${escapeHtml(row.UpdatedBy || '-')}</td></tr>`,
        },
        '/pages/audit-trail/depreciation-runs-audit.html': {
            module: 'audit', action: 'depreciation-runs', colspan: 9,
            init: async ([action, , runBy, auditedBy]) => {
                fillSelect(action, await loadAuditActions('All'), 'Value', 'Text', 'All');
                fillSelect(runBy, await loadUsers(), 'UserId', 'FullName', 'All');
                fillSelect(auditedBy, await loadUsers(), 'UserId', 'FullName', 'All');
            },
            getParams: ([action, runId, runById, auditedById, periodFrom, periodTo, dateFrom, dateTo]) => ({ AuditAction: action.value, RunId: runId.value, RunById: runById.value, AuditedById: auditedById.value, PeriodFrom: periodFrom.value, PeriodTo: periodTo.value, DateFrom: dateFrom.value, DateTo: dateTo.value, Page: 1, PageSize: 200 }),
            renderRow: (row) => `<tr><td>${escapeHtml(formatAuditAction(row.AuditAction))}</td><td>${escapeHtml(String(row.AuditId || ''))}</td><td>${escapeHtml(String(row.RunId || ''))}</td><td>${escapeHtml(formatDate(row.PeriodStart))}</td><td>${escapeHtml(formatDate(row.PeriodEnd))}</td><td>${escapeHtml(row.RunBy || '-')}</td><td>${escapeHtml(row.AuditedBy || '-')}</td><td>${escapeHtml(row.CreatedOn || '-')}</td><td>${escapeHtml(row.UpdatedOn || '-')}</td></tr>`,
        },
        '/pages/audit-trail/depreciation-entries-audit.html': {
            module: 'audit', action: 'depreciation-entries', colspan: 10,
            init: async ([action, , , , user]) => {
                fillSelect(action, await loadAuditActions('All'), 'Value', 'Text', 'All');
                fillSelect(user, await loadUsers(), 'UserId', 'FullName', 'All');
            },
            getParams: ([action, entryId, runId, assetId, userId, dateFrom, dateTo]) => ({ AuditAction: action.value, EntryId: entryId.value, RunId: runId.value, AssetId: assetId.value, UserId: userId.value, DateFrom: dateFrom.value, DateTo: dateTo.value, Page: 1, PageSize: 200 }),
            renderRow: (row) => `<tr><td>${escapeHtml(formatAuditAction(row.AuditAction))}</td><td>${escapeHtml(String(row.AuditId || ''))}</td><td>${escapeHtml(String(row.EntryId || ''))}</td><td>${escapeHtml(String(row.RunId || ''))}</td><td>${escapeHtml(String(row.AssetId || ''))}</td><td>${escapeHtml(row.AssetCode || '-')}</td><td>${escapeHtml(row.CreatedOn || '-')}</td><td>${escapeHtml(row.CreatedBy || '-')}</td><td>${escapeHtml(row.UpdatedOn || '-')}</td><td>${escapeHtml(row.UpdatedBy || '-')}</td></tr>`,
        },
        '/pages/audit-trail/verification-drive-audit.html': {
            module: 'audit', action: 'verification-drive', colspan: 9,
            init: async ([action, , location, processOwner, driveStatus]) => {
                fillSelect(action, await loadAuditActions('All'), 'Value', 'Text', 'All');
                fillSelect(location, await loadLocations('All'), 'Id', 'Val', 'All');
                fillSelect(processOwner, await loadUsers(), 'UserId', 'FullName', 'All');
                fillSelect(driveStatus, await loadLookup(AMS_LOOKUPS.DRIVE_STATUS, 'All'), 'Value', 'Text', 'All');
            },
            getParams: ([action, driveId, locationId, processOwnerId, driveStatusId, dateFrom, dateTo]) => ({ AuditAction: action.value, DriveId: driveId.value, LocationId: locationId.value, ProcessOwnerId: processOwnerId.value, DriveStatusId: driveStatusId.value, DateFrom: dateFrom.value, DateTo: dateTo.value, Page: 1, PageSize: 200 }),
            renderRow: (row) => `<tr><td>${escapeHtml(formatAuditAction(row.AuditAction))}</td><td>${escapeHtml(String(row.AuditId || ''))}</td><td>${escapeHtml(String(row.DriveId || ''))}</td><td>${escapeHtml(row.DriveName || '-')}</td><td>${escapeHtml(row.LocationName || '-')}</td><td>${escapeHtml(row.ProcessOwner || '-')}</td><td>${escapeHtml(row.DriveStatusId || '-')}</td><td>${escapeHtml(row.CreatedOn || '-')}</td><td>${escapeHtml(row.UpdatedOn || '-')}</td></tr>`,
        },
        '/pages/audit-trail/verification-lines-audit.html': {
            module: 'audit', action: 'verification-lines', colspan: 10,
            init: async ([action, , , , verifiedBy]) => {
                fillSelect(action, await loadAuditActions('All'), 'Value', 'Text', 'All');
                fillSelect(verifiedBy, await loadUsers(), 'UserId', 'FullName', 'All');
            },
            getParams: ([action, lineId, driveId, assetId, verifiedById, dateFrom, dateTo]) => ({ AuditAction: action.value, LineId: lineId.value, DriveId: driveId.value, AssetId: assetId.value, VerifiedById: verifiedById.value, DateFrom: dateFrom.value, DateTo: dateTo.value, Page: 1, PageSize: 200 }),
            renderRow: (row) => `<tr><td>${escapeHtml(formatAuditAction(row.AuditAction))}</td><td>${escapeHtml(String(row.AuditId || ''))}</td><td>${escapeHtml(String(row.LineId || ''))}</td><td>${escapeHtml(String(row.DriveId || ''))}</td><td>${escapeHtml(String(row.AssetId || ''))}</td><td>${escapeHtml(row.AssetCode || '-')}</td><td>${escapeHtml(row.VerifiedBy || '-')}</td><td>${escapeHtml(row.VerifiedOn || '-')}</td><td>${escapeHtml(row.CreatedOn || '-')}</td><td>${escapeHtml(row.UpdatedOn || '-')}</td></tr>`,
        },
        '/pages/audit-trail/unregistered-reports-audit.html': {
            module: 'audit', action: 'unregistered-reports', colspan: 10,
            init: async ([action, , location, reportedBy, reportStatus, resolutionStatus]) => {
                fillSelect(action, await loadAuditActions('All'), 'Value', 'Text', 'All');
                fillSelect(location, await loadLocations('All'), 'Id', 'Val', 'All');
                fillSelect(reportedBy, await loadUsers(), 'UserId', 'FullName', 'All');
                fillSelect(reportStatus, await loadLookup(AMS_LOOKUPS.REPORT_STATUS, 'All'), 'Value', 'Text', 'All');
                fillSelect(resolutionStatus, await loadLookup(AMS_LOOKUPS.RESOLUTION_STATUS, 'All'), 'Value', 'Text', 'All');
            },
            getParams: ([action, reportId, locationId, reportedById, reportStatusId, resolutionStatusId, dateFrom, dateTo]) => ({ AuditAction: action.value, ReportId: reportId.value, LocationId: locationId.value, ReportedById: reportedById.value, ReportStatusId: reportStatusId.value, ResolutionStatusId: resolutionStatusId.value, DateFrom: dateFrom.value, DateTo: dateTo.value, Page: 1, PageSize: 200 }),
            renderRow: (row) => `<tr><td>${escapeHtml(formatAuditAction(row.AuditAction))}</td><td>${escapeHtml(String(row.AuditId || ''))}</td><td>${escapeHtml(String(row.ReportId || ''))}</td><td>${escapeHtml(row.LocationName || '-')}</td><td>${escapeHtml(row.ObservedName || '-')}</td><td>${escapeHtml(row.ReportedBy || '-')}</td><td>${escapeHtml(row.ReportStatus || '-')}</td><td>${escapeHtml(row.ResolutionStatus || '-')}</td><td>${escapeHtml(row.CreatedOn || '-')}</td><td>${escapeHtml(row.UpdatedOn || '-')}</td></tr>`,
        },
        '/pages/audit-trail/unregistered-report-attachments-audit.html': {
            module: 'audit', action: 'unregistered-report-attachments', colspan: 9,
            init: async ([action, , , user]) => {
                fillSelect(action, await loadAuditActions('All'), 'Value', 'Text', 'All');
                fillSelect(user, await loadUsers(), 'UserId', 'FullName', 'All');
            },
            getParams: ([action, reportId, attachmentId, userId, dateFrom, dateTo]) => ({ AuditAction: action.value, ReportId: reportId.value, AttachmentId: attachmentId.value, UserId: userId.value, DateFrom: dateFrom.value, DateTo: dateTo.value, Page: 1, PageSize: 200 }),
            renderRow: (row) => `<tr><td>${escapeHtml(formatAuditAction(row.AuditAction))}</td><td>${escapeHtml(String(row.AuditId || ''))}</td><td>${escapeHtml(String(row.AttachmentId || ''))}</td><td>${escapeHtml(String(row.ReportId || ''))}</td><td>${escapeHtml(row.OriginalFileName || '-')}</td><td>${escapeHtml(row.UploadedBy || '-')}</td><td>${escapeHtml(row.UploadedOn || '-')}</td><td>${escapeHtml(row.CreatedOn || '-')}</td><td>${escapeHtml(row.UpdatedOn || '-')}</td></tr>`,
        },
    };

    document.addEventListener('DOMContentLoaded', async () => {
        initSearchPanelCollapse();
        const path = pagePath();
        const entry = Object.entries(configs).find(([suffix]) => path.endsWith(suffix));
        if (!entry) return;
        await runConfig(entry[1]);
    });
})();
