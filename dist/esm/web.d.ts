import { WebPlugin } from '@capacitor/core';
import type { BackgroundGeolocationPlugin, ConfigureOptions, SwitchModeOptions, DeleteLocationOptions, GetCurrentLocationOptions, GetLogEntriesOptions, RegisterHeadlessTaskOptions, EndTaskOptions, BackgroundGeolocationConfig, PluginStatus, BackgroundLocation, LocationsResult, LogEntriesResult, IsLocationEnabledResult, StartTaskResult } from './definitions';
export declare class BackgroundGeolocationWeb extends WebPlugin implements BackgroundGeolocationPlugin {
    private notSupported;
    configure(_options: ConfigureOptions): Promise<void>;
    start(): Promise<void>;
    stop(): Promise<void>;
    switchMode(_options: SwitchModeOptions): Promise<void>;
    getConfig(): Promise<BackgroundGeolocationConfig>;
    checkStatus(): Promise<PluginStatus>;
    getStationaryLocation(): Promise<BackgroundLocation | void>;
    isLocationEnabled(): Promise<IsLocationEnabledResult>;
    showAppSettings(): Promise<void>;
    showLocationSettings(): Promise<void>;
    getLocations(): Promise<LocationsResult>;
    getValidLocations(): Promise<LocationsResult>;
    getValidLocationsAndDelete(): Promise<LocationsResult>;
    deleteLocation(_options: DeleteLocationOptions): Promise<void>;
    deleteAllLocations(): Promise<void>;
    getCurrentLocation(_options?: GetCurrentLocationOptions): Promise<BackgroundLocation>;
    getLogEntries(_options: GetLogEntriesOptions): Promise<LogEntriesResult>;
    startTask(): Promise<StartTaskResult>;
    endTask(_options: EndTaskOptions): Promise<void>;
    forceSync(): Promise<void>;
    registerHeadlessTask(_options: RegisterHeadlessTaskOptions): Promise<void>;
    addEventListener(): Promise<void>;
    removeEventListener(): Promise<void>;
}
