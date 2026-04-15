import { WebPlugin } from '@capacitor/core';
export class BackgroundGeolocationWeb extends WebPlugin {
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
//# sourceMappingURL=web.js.map