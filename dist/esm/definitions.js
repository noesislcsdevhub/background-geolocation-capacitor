// =============================================================================
// CONSTANTS
//
// These mirror the constants exposed by the original Cordova plugin's
// www/BackgroundGeolocation.js. They are re-exported here so that consumer
// code that previously did `BackgroundGeolocation.HIGH_ACCURACY` can be
// rewritten to import them as named constants.
// =============================================================================
export const Provider = {
    DISTANCE_FILTER_PROVIDER: 0,
    ACTIVITY_PROVIDER: 1,
    RAW_PROVIDER: 2,
};
export const OperationalMode = {
    BACKGROUND_MODE: 0,
    FOREGROUND_MODE: 1,
};
export const AuthorizationStatus = {
    NOT_AUTHORIZED: 0,
    AUTHORIZED: 1,
    AUTHORIZED_FOREGROUND: 2,
};
export const Accuracy = {
    HIGH_ACCURACY: 0,
    MEDIUM_ACCURACY: 100,
    LOW_ACCURACY: 1000,
    PASSIVE_ACCURACY: 10000,
};
export const LogLevel = {
    ERROR: 'ERROR',
    WARN: 'WARN',
    INFO: 'INFO',
    DEBUG: 'DEBUG',
    TRACE: 'TRACE',
};
export const ErrorCode = {
    PERMISSION_DENIED: 1,
    LOCATION_UNAVAILABLE: 2,
    TIMEOUT: 3,
};
//# sourceMappingURL=definitions.js.map