(function () {
    const toastHostId = 'amsToastHost';

    window.AMS_LOOKUPS = {
        ROLE: 1,
        OWNERSHIP_TYPE: 2,
        ACCOUNTING_TREATMENT: 3,
        ASSET_TYPE: 4,
        ASSET_STATUS: 5,
        DEPRECIATION_METHOD: 6,
        DISPOSAL_TYPE: 7,
        ATTACHMENT_TYPE: 8,
        AUDIT_STATUS: 9,
        CONDITION_STATUS: 10,
        LOCATION_TYPE: 11,
        MOVEMENT_TYPE: 12,
        REPORT_STATUS: 13,
        RESOLUTION_STATUS: 14,
        CUSTODIAN_TYPE: 15,
        MOVEMENT_REASON: 16,
        DRIVE_TYPE: 17,
        DEPRECIATION_RUN_STATUS: 18,
        REVIEW_STATUS: 19,
        VERIFICATION_METHOD: 20,
        DRIVE_STATUS: 22
    };

    function getElement(target) {
        return typeof target === 'string' ? document.getElementById(target) : target;
    }

    function toArray(value) {
        return Array.isArray(value) ? value : [];
    }

    window.escapeHtml = function escapeHtml(value) {
        return String(value ?? '').replace(/[&<>"']/g, (char) => ({
            '&': '&amp;',
            '<': '&lt;',
            '>': '&gt;',
            '"': '&quot;',
            "'": '&#39;'
        }[char]));
    };

    window.formatCurrency = function formatCurrency(value) {
        const amount = Number(value || 0);
        return new Intl.NumberFormat('en-IN', { style: 'currency', currency: 'INR', maximumFractionDigits: 2 }).format(amount);
    };

    window.formatDate = function formatDate(value) {
        if (!value) return '';
        const date = new Date(value);
        if (Number.isNaN(date.getTime())) return String(value);
        return date.toISOString().slice(0, 10);
    };

    window.amsBool = function amsBool(value) {
        if (typeof value === 'boolean') return value;
        if (typeof value === 'number') return value === 1;
        return ['1', 'true', 'yes', 'active'].includes(String(value).toLowerCase());
    };

    window.amsToInt = function amsToInt(value) {
        if (value === null || value === undefined || value === '') return null;
        const parsed = parseInt(value, 10);
        return Number.isNaN(parsed) ? null : parsed;
    };

    window.amsToFloat = function amsToFloat(value) {
        if (value === null || value === undefined || value === '') return null;
        const parsed = parseFloat(value);
        return Number.isNaN(parsed) ? null : parsed;
    };

    window.amsTrimToNull = function amsTrimToNull(value) {
        const trimmed = String(value ?? '').trim();
        return trimmed === '' ? null : trimmed;
    };

    window.amsNullIfEmpty = window.amsTrimToNull;

    window.amsGetRows = function amsGetRows(response) {
        return toArray(response?.data);
    };

    window.amsGetRecord = function amsGetRecord(response) {
        const { data } = response || {};
        if (Array.isArray(data)) return data[0] || null;
        return data || null;
    };

    window.amsGetTotalCount = function amsGetTotalCount(response, rows = []) {
        const direct = response?.data?.TotalCount ?? response?.TotalCount;
        if (direct !== undefined && direct !== null) {
            return Number(direct) || 0;
        }

        const firstRow = Array.isArray(rows) && rows.length ? rows[0] : null;
        if (firstRow?.TotalCount !== undefined && firstRow?.TotalCount !== null) {
            return Number(firstRow.TotalCount) || rows.length;
        }

        return Array.isArray(rows) ? rows.length : 0;
    };

    window.amsQueryParam = function amsQueryParam(name) {
        return new URLSearchParams(window.location.search).get(name);
    };

    window.amsQueryFilterValue = function amsQueryFilterValue(target) {
        const element = getElement(target);
        if (!element) return null;
        const value = String(element.value ?? '').trim();
        return value === '' || value === '0' ? null : value;
    };

    window.amsSetValue = function amsSetValue(target, value) {
        const element = getElement(target);
        if (!element) return;
        if (element.type === 'checkbox') {
            element.checked = amsBool(value);
            return;
        }
        element.value = value ?? '';
    };

    window.amsSetDateTimeLocal = function amsSetDateTimeLocal(target, value) {
        const element = getElement(target);
        if (!element) return;
        if (!value) {
            element.value = '';
            return;
        }

        const parsed = new Date(String(value).replace(' ', 'T'));
        if (!Number.isNaN(parsed.getTime())) {
            const offset = parsed.getTimezoneOffset();
            const local = new Date(parsed.getTime() - offset * 60000);
            element.value = local.toISOString().slice(0, 16);
            return;
        }

        element.value = String(value).slice(0, 16);
    };

    window.amsToSqlDateTime = function amsToSqlDateTime(value) {
        if (!value) return null;
        return String(value).replace('T', ' ') + ':00';
    };

    window.amsFormData = function amsFormData(containerId, transform) {
        const container = getElement(containerId);
        const data = {};
        container?.querySelectorAll('[data-field]').forEach((field) => {
            data[field.dataset.field] = field.type === 'checkbox' ? (field.checked ? 1 : 0) : field.value;
        });
        return typeof transform === 'function' ? transform(data) : data;
    };

    window.amsRequireFields = function amsRequireFields(data, fields) {
        for (const [key, label] of fields) {
            const value = data[key];
            if (value === null || value === undefined || value === '' || value === 0) {
                return `${label} is required.`;
            }
        }
        return null;
    };

    window.amsValidateMaxLength = function amsValidateMaxLength(value, maxLength, label) {
        if (value && String(value).length > maxLength) {
            return `${label} must be ${maxLength} characters or fewer.`;
        }
        return null;
    };

    window.amsValidateDecimal = function amsValidateDecimal(value, precision, scale, label, options = {}) {
        const raw = String(value ?? '').trim();
        if (raw === '') {
            if (options.required) {
                return { valid: false, message: label + ' is required.', value: null };
            }
            return { valid: true, message: '', value: null };
        }

        const normalized = raw.replace(/,/g, '');
        if (!/^-?\d+(\.\d+)?$/.test(normalized)) {
            return { valid: false, message: label + ' must be a valid number.', value: null };
        }

        const numberValue = Number(normalized);
        if (!Number.isFinite(numberValue)) {
            return { valid: false, message: label + ' must be a valid number.', value: null };
        }

        if (options.min !== undefined && numberValue < options.min) {
            return { valid: false, message: label + ' must be at least ' + options.min + '.', value: null };
        }

        if (options.max !== undefined && numberValue > options.max) {
            return { valid: false, message: label + ' must be at most ' + options.max + '.', value: null };
        }

        const negative = normalized.startsWith('-');
        const unsigned = negative ? normalized.slice(1) : normalized;
        const parts = unsigned.split('.');
        const integerDigits = (parts[0] || '').replace(/^0+(?=\d)/, '').length;
        const fractionDigits = (parts[1] || '').length;
        const totalDigits = integerDigits + fractionDigits;
        const maxIntegerDigits = precision - scale;

        if (fractionDigits > scale) {
            return { valid: false, message: label + ' can have at most ' + scale + ' decimal places.', value: null };
        }

        if (totalDigits > precision || integerDigits > maxIntegerDigits) {
            return { valid: false, message: label + ' exceeds DECIMAL(' + precision + ',' + scale + ') limits.', value: null };
        }

        return { valid: true, message: '', value: normalized };
    };

    window.amsBadge = function amsBadge(text, tone) {
        const palette = {
            success: { bg: '#dcfce7', color: '#166534' },
            danger: { bg: '#fee2e2', color: '#991b1b' },
            warning: { bg: '#fef3c7', color: '#92400e' },
            info: { bg: '#dbeafe', color: '#1d4ed8' },
        };
        const style = palette[tone] || { bg: '#e2e8f0', color: '#334155' };
        return `<span style="display:inline-block;padding:4px 8px;border-radius:999px;background:${style.bg};color:${style.color};font-size:12px;font-weight:600;">${escapeHtml(text || '-')}</span>`;
    };

    window.amsPopulateOptions = function amsPopulateOptions(target, rows, valueKey = 'Value', textKey = 'Text', placeholderText = null, placeholderValue = '') {
        const select = getElement(target);
        if (!select) return;
        const items = toArray(rows);
        const normalizedPlaceholderText = String(placeholderText ?? '').trim().toLowerCase();
        const normalizedPlaceholderValue = String(placeholderValue ?? '').trim().toLowerCase();
        const seen = new Set();
        const normalizedItems = items.filter((item) => {
            const itemValue = String(item[valueKey] ?? item.Id ?? '').trim();
            const itemText = String(item[textKey] ?? item.Val ?? item.Text ?? '').trim();
            const key = `${itemText.toLowerCase()}|${itemValue.toLowerCase()}`;
            if (seen.has(key)) return false;
            if (itemText === '' && itemValue === '') return false;
            seen.add(key);
            return true;
        });

        const hasEquivalentPlaceholder = normalizedPlaceholderText !== '' && normalizedItems.some((item) => {
            const itemValue = String(item[valueKey] ?? item.Id ?? '').trim().toLowerCase();
            const itemText = String(item[textKey] ?? item.Val ?? item.Text ?? '').trim().toLowerCase();
            return (
                itemText === normalizedPlaceholderText
                || itemValue === normalizedPlaceholderValue
                || (normalizedPlaceholderText === 'all' && (itemText === 'all' || itemValue === 'all'))
            );
        });

        const options = normalizedItems.map((item) => `<option value="${escapeHtml(item[valueKey] ?? item.Id ?? '')}">${escapeHtml(item[textKey] ?? item.Val ?? item.Text ?? '')}</option>`);

        if (placeholderText && !hasEquivalentPlaceholder) {
            options.unshift(`<option value="${escapeHtml(placeholderValue)}">${escapeHtml(placeholderText)}</option>`);
        }

        select.innerHTML = options.join('');
    };

    window.populateDropdown = window.amsPopulateOptions;

    window.amsLoadLookup = async function amsLoadLookup(target, lookupId, options = {}) {
        const response = await AMS_API.get('api/lookups', {
            LUMasterId: lookupId,
            UiMode: options.uiMode ?? 0,
            HeaderText: options.headerText ?? ''
        });
        amsPopulateOptions(target, response.data || [], 'Value', 'Text');
        return response;
    };

    window.amsLoadEntity = async function amsLoadEntity(target, entityId, options = {}) {
        const response = await AMS_API.get('api/entities/dropdown', {
            EntityId: entityId,
            EntityFilterId: options.entityFilterId ?? null,
            Search: options.search ?? null,
            IncludeInactive: options.includeInactive ?? 0,
            IncludeHeader: options.includeHeader ?? 1,
            HeaderId: options.headerId ?? 0,
            HeaderVal: options.headerVal ?? ''
        });
        amsPopulateOptions(target, response.data || [], 'Id', 'Val');
        return response;
    };

    function ensureToastHost() {
        let host = document.getElementById(toastHostId);
        if (host) return host;
        host = document.createElement('div');
        host.id = toastHostId;
        host.style.cssText = 'position:fixed;top:16px;right:16px;z-index:9999;display:flex;flex-direction:column;gap:10px;';
        document.body.appendChild(host);
        return host;
    }

    window.showToast = function showToast(message, type = 'success') {
        const host = ensureToastHost();
        const toast = document.createElement('div');
        const color = type === 'error' ? '#991b1b' : '#166534';
        const background = type === 'error' ? '#fee2e2' : '#dcfce7';
        toast.style.cssText = `min-width:240px;max-width:360px;padding:12px 14px;border-radius:10px;background:${background};color:${color};box-shadow:0 10px 25px rgba(15,23,42,.12);font-size:14px;`;
        toast.textContent = message;
        host.appendChild(toast);
        setTimeout(() => toast.remove(), 3500);
    };

    window.amsCreatePagination = function amsCreatePagination(config = {}) {
        const container = getElement(config.container);
        if (!container) {
            return {
                get page() { return 1; },
                get pageSize() { return 10; },
                update() {},
                setLoading() {},
                reset() {},
            };
        }

        container.innerHTML = '';
        container.classList.add('pagination');

        const controls = document.createElement('div');
        controls.className = 'pagination-controls';

        const pageSizeSelect = document.createElement('select');
        pageSizeSelect.className = 'pagination-select';
        (config.pageSizeOptions || [10, 20, 50, 100]).forEach((size) => {
            const option = document.createElement('option');
            option.value = String(size);
            option.textContent = `${size} / page`;
            pageSizeSelect.appendChild(option);
        });
        controls.appendChild(pageSizeSelect);

        const info = document.createElement('span');
        info.className = 'pagination-summary';
        controls.appendChild(info);

        const nav = document.createElement('div');
        nav.className = 'pagination-nav';

        const prevBtn = document.createElement('button');
        prevBtn.type = 'button';
        prevBtn.className = 'btn btn-outline btn-sm';
        prevBtn.textContent = 'Prev';

        const pageLabel = document.createElement('span');
        pageLabel.className = 'pagination-page';

        const nextBtn = document.createElement('button');
        nextBtn.type = 'button';
        nextBtn.className = 'btn btn-outline btn-sm';
        nextBtn.textContent = 'Next';

        nav.append(prevBtn, pageLabel, nextBtn);
        container.append(controls, nav);

        const state = {
            page: Math.max(1, Number(config.page) || 1),
            pageSize: Number(config.pageSize) || 10,
            totalCount: 0,
            loadedCount: 0,
        };

        const normalizePageSize = () => {
            if (!Array.from(pageSizeSelect.options).some((option) => Number(option.value) === state.pageSize)) {
                const option = document.createElement('option');
                option.value = String(state.pageSize);
                option.textContent = `${state.pageSize} / page`;
                pageSizeSelect.appendChild(option);
            }
            pageSizeSelect.value = String(state.pageSize);
        };

        const totalPages = () => {
            if (!state.totalCount) return 1;
            return Math.max(1, Math.ceil(state.totalCount / state.pageSize));
        };

        const render = (message) => {
            normalizePageSize();
            const pages = totalPages();
            const start = state.totalCount ? ((state.page - 1) * state.pageSize) + 1 : 0;
            const end = state.totalCount ? Math.min(state.totalCount, start + state.loadedCount - 1) : 0;

            info.textContent = message || (state.totalCount ? `Showing ${start}-${end} of ${state.totalCount}` : 'Showing 0-0 of 0');
            pageLabel.textContent = `Page ${state.totalCount ? state.page : 1} / ${pages}`;
            prevBtn.disabled = state.page <= 1;
            nextBtn.disabled = !state.totalCount || state.page >= pages;
        };

        pageSizeSelect.addEventListener('change', () => {
            state.pageSize = Number(pageSizeSelect.value) || state.pageSize;
            state.page = 1;
            config.onChange?.({ page: state.page, pageSize: state.pageSize });
        });

        prevBtn.addEventListener('click', () => {
            if (state.page <= 1) return;
            state.page -= 1;
            config.onChange?.({ page: state.page, pageSize: state.pageSize });
        });

        nextBtn.addEventListener('click', () => {
            if (state.page >= totalPages()) return;
            state.page += 1;
            config.onChange?.({ page: state.page, pageSize: state.pageSize });
        });

        render(config.initialMessage || 'Use filters and click Search to load data.');

        return {
            get page() { return state.page; },
            get pageSize() { return state.pageSize; },
            update(meta = {}) {
                state.page = Math.max(1, Number(meta.page) || state.page);
                state.pageSize = Number(meta.pageSize) || state.pageSize;
                state.totalCount = Math.max(0, Number(meta.totalCount) || 0);
                state.loadedCount = Math.max(0, Number(meta.loadedCount) || 0);
                render(meta.message);
            },
            setLoading(message = 'Loading...') {
                render(message);
            },
            reset(message = 'Use filters and click Search to load data.') {
                state.page = 1;
                state.totalCount = 0;
                state.loadedCount = 0;
                render(message);
            },
        };
    };

    document.addEventListener('DOMContentLoaded', () => {
        const currentPage = window.location.pathname.split('/').pop();
        const flash = window.AMS_API?.consumeFlash?.(currentPage);
        if (flash?.message) {
            showToast(flash.message, flash.type || 'success');
        }
    });
})();




