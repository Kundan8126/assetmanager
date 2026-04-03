(function () {
    function getAppScriptUrl(fileName) {
        return document.querySelector(`script[src*="js/${fileName}"]`)?.src || window.location.href;
    }

    function buildUrl(path, params) {
        const cleaned = String(path || '').replace(/^\/+/, '');
        const base = new URL('../' + cleaned, getAppScriptUrl('api.js'));

        if (params && typeof params === 'object') {
            Object.entries(params).forEach(([key, value]) => {
                if (value === undefined || value === null || value === '') {
                    return;
                }
                base.searchParams.set(key, String(value));
            });
        }

        return base.toString();
    }

    function getStoredSession() {
        try {
            const raw = localStorage.getItem('ams.session');
            return raw ? JSON.parse(raw) : null;
        } catch (error) {
            return null;
        }
    }

    function setStoredSession(session) {
        try {
            localStorage.setItem('ams.session', JSON.stringify(session));
        } catch (error) {
            console.warn('Unable to store session.', error);
        }
    }

    function clearStoredSession() {
        try {
            localStorage.removeItem('ams.session');
        } catch (error) {
            console.warn('Unable to clear session.', error);
        }
    }

    async function request(method, path, payload, options = {}) {
        const config = {
            method,
            credentials: 'same-origin',
            headers: {
                'Accept': 'application/json'
            }
        };

        let url = buildUrl(path, method === 'GET' ? payload : undefined);
        if (method !== 'GET') {
            config.headers['Content-Type'] = 'application/json';
            config.body = JSON.stringify(payload || {});
        }

        const response = await fetch(url, config);
        let data = null;
        try {
            data = await response.json();
        } catch (error) {
            data = { success: false, message: 'Invalid server response.' };
        }

        if (!response.ok || !data.success) {
            if (response.status === 401 && !options.suppress401Redirect) {
                clearStoredSession();
                if (!window.location.pathname.toLowerCase().endsWith('/pages/login.html')) {
                    window.location.href = new URL('../pages/login.html', getAppScriptUrl('api.js')).pathname;
                }
            }
            const error = new Error(data.message || 'Request failed.');
            error.status = response.status;
            error.payload = data;
            throw error;
        }

        return data;
    }

    window.AMS_API = {
        get(path, params) {
            return request('GET', path, params);
        },
        post(path, payload, options) {
            return request('POST', path, payload, options);
        },
        put(path, payload, options) {
            return request('PUT', path, payload, options);
        },
        setSession(session) {
            setStoredSession(session);
        },
        clearSession() {
            clearStoredSession();
        },
        getCachedSession() {
            return getStoredSession();
        },
        async getSession(force = false) {
            if (!force) {
                const cached = getStoredSession();
                if (cached?.userId) {
                    return cached;
                }
            }

            const response = await request('GET', 'api/auth/session', null, { suppress401Redirect: true });
            setStoredSession(response.data);
            return response.data;
        },
        async ensureActionContext() {
            const session = await this.getSession(true);
            return {
                actionById: session?.userId || null,
                roleId: session?.roleId || null,
                userCode: session?.userCode || null,
                fullName: session?.fullName || null,
            };
        },
        getActionById() {
            return this.getCachedSession()?.userId || null;
        },
        async getActionByIdOrThrow() {
            const actionById = this.getActionById();
            if (actionById) {
                return actionById;
            }
            const session = await this.getSession(true);
            if (!session?.userId) {
                throw new Error('Your session has expired. Please sign in again.');
            }
            return session.userId;
        },
        async logout() {
            try {
                await request('POST', 'api/users/logout', {}, { suppress401Redirect: true });
            } finally {
                clearStoredSession();
            }
        },
        setFlash(message, type, redirectPage) {
            try {
                localStorage.setItem('ams.flash', JSON.stringify({ message, type, redirectPage }));
            } catch (error) {
                console.warn('Unable to store flash message.', error);
            }
        },
        consumeFlash(currentPage) {
            try {
                const raw = localStorage.getItem('ams.flash');
                if (!raw) return null;
                const flash = JSON.parse(raw);
                if (!flash || (flash.redirectPage && flash.redirectPage !== currentPage)) {
                    return null;
                }
                localStorage.removeItem('ams.flash');
                return flash;
            } catch (error) {
                return null;
            }
        }
    };
})();
