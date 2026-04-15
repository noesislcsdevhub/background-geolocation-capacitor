var capacitorBackgroundGeolocation = (function (exports, core) {
    'use strict';

    // =============================================================================
    // CONSTANTS
    //
    // These mirror the constants exposed by the original Cordova plugin's
    // www/BackgroundGeolocation.js. They are re-exported here so that consumer
    // code that previously did `BackgroundGeolocation.HIGH_ACCURACY` can be
    // rewritten to import them as named constants.
    // =============================================================================
    const Provider = {
        DISTANCE_FILTER_PROVIDER: 0,
        ACTIVITY_PROVIDER: 1,
        RAW_PROVIDER: 2,
    };
    const OperationalMode = {
        BACKGROUND_MODE: 0,
        FOREGROUND_MODE: 1,
    };
    const AuthorizationStatus = {
        NOT_AUTHORIZED: 0,
        AUTHORIZED: 1,
        AUTHORIZED_FOREGROUND: 2,
    };
    const Accuracy = {
        HIGH_ACCURACY: 0,
        MEDIUM_ACCURACY: 100,
        LOW_ACCURACY: 1000,
        PASSIVE_ACCURACY: 10000,
    };
    const LogLevel = {
        ERROR: 'ERROR',
        WARN: 'WARN',
        INFO: 'INFO',
        DEBUG: 'DEBUG',
        TRACE: 'TRACE',
    };
    const ErrorCode = {
        PERMISSION_DENIED: 1,
        LOCATION_UNAVAILABLE: 2,
        TIMEOUT: 3,
    };

    // Plugin name MUST remain "BackgroundGeolocation" so that OutSystems consumer
    // code that previously called cordova.exec(..., "BackgroundGeolocation", ...)
    // can be transparently dispatched to either runtime by an OS-level wrapper.
    const BackgroundGeolocation = core.registerPlugin('BackgroundGeolocation', {
        web: () => Promise.resolve().then(function () { return web; }).then((m) => new m.BackgroundGeolocationWeb()),
    });

    class BackgroundGeolocationWeb extends core.WebPlugin {
        notSupported(method) {
            throw this.unimplemented(`${method} is not supported on the web platform.`);
        }
        configure(_options) {
            return this.notSupported('configure');
        }
        start() {
            return this.notSupported('start');
        }
        stop() {
            return this.notSupported('stop');
        }
        switchMode(_options) {
            return this.notSupported('switchMode');
        }
        getConfig() {
            return this.notSupported('getConfig');
        }
        checkStatus() {
            return this.notSupported('checkStatus');
        }
        getStationaryLocation() {
            return this.notSupported('getStationaryLocation');
        }
        isLocationEnabled() {
            return this.notSupported('isLocationEnabled');
        }
        showAppSettings() {
            return this.notSupported('showAppSettings');
        }
        showLocationSettings() {
            return this.notSupported('showLocationSettings');
        }
        getLocations() {
            return this.notSupported('getLocations');
        }
        getValidLocations() {
            return this.notSupported('getValidLocations');
        }
        getValidLocationsAndDelete() {
            return this.notSupported('getValidLocationsAndDelete');
        }
        deleteLocation(_options) {
            return this.notSupported('deleteLocation');
        }
        deleteAllLocations() {
            return this.notSupported('deleteAllLocations');
        }
        getCurrentLocation(_options) {
            return this.notSupported('getCurrentLocation');
        }
        getLogEntries(_options) {
            return this.notSupported('getLogEntries');
        }
        startTask() {
            return this.notSupported('startTask');
        }
        endTask(_options) {
            return this.notSupported('endTask');
        }
        forceSync() {
            return this.notSupported('forceSync');
        }
        registerHeadlessTask(_options) {
            return this.notSupported('registerHeadlessTask');
        }
        addEventListener() {
            return Promise.resolve();
        }
        removeEventListener() {
            return Promise.resolve();
        }
    }

    var web = /*#__PURE__*/Object.freeze({
        __proto__: null,
        BackgroundGeolocationWeb: BackgroundGeolocationWeb
    });

    exports.Accuracy = Accuracy;
    exports.AuthorizationStatus = AuthorizationStatus;
    exports.BackgroundGeolocation = BackgroundGeolocation;
    exports.ErrorCode = ErrorCode;
    exports.LogLevel = LogLevel;
    exports.OperationalMode = OperationalMode;
    exports.Provider = Provider;

    return exports;

})({}, capacitorExports);
//# sourceMappingURL=plugin.js.map
