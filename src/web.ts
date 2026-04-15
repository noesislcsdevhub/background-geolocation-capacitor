import { WebPlugin } from '@capacitor/core';

import type {
  BackgroundGeolocationPlugin,
  ConfigureOptions,
  SwitchModeOptions,
  DeleteLocationOptions,
  GetCurrentLocationOptions,
  GetLogEntriesOptions,
  RegisterHeadlessTaskOptions,
  EndTaskOptions,
  BackgroundGeolocationConfig,
  PluginStatus,
  BackgroundLocation,
  LocationsResult,
  LogEntriesResult,
  IsLocationEnabledResult,
  StartTaskResult,
} from './definitions';

export class BackgroundGeolocationWeb
  extends WebPlugin
  implements BackgroundGeolocationPlugin
{
  private notSupported(method: string): never {
    throw this.unimplemented(`${method} is not supported on the web platform.`);
  }

  configure(_options: ConfigureOptions): Promise<void> {
    return this.notSupported('configure');
  }
  start(): Promise<void> {
    return this.notSupported('start');
  }
  stop(): Promise<void> {
    return this.notSupported('stop');
  }
  switchMode(_options: SwitchModeOptions): Promise<void> {
    return this.notSupported('switchMode');
  }
  getConfig(): Promise<BackgroundGeolocationConfig> {
    return this.notSupported('getConfig');
  }
  checkStatus(): Promise<PluginStatus> {
    return this.notSupported('checkStatus');
  }
  getStationaryLocation(): Promise<BackgroundLocation | void> {
    return this.notSupported('getStationaryLocation');
  }
  isLocationEnabled(): Promise<IsLocationEnabledResult> {
    return this.notSupported('isLocationEnabled');
  }
  showAppSettings(): Promise<void> {
    return this.notSupported('showAppSettings');
  }
  showLocationSettings(): Promise<void> {
    return this.notSupported('showLocationSettings');
  }
  getLocations(): Promise<LocationsResult> {
    return this.notSupported('getLocations');
  }
  getValidLocations(): Promise<LocationsResult> {
    return this.notSupported('getValidLocations');
  }
  getValidLocationsAndDelete(): Promise<LocationsResult> {
    return this.notSupported('getValidLocationsAndDelete');
  }
  deleteLocation(_options: DeleteLocationOptions): Promise<void> {
    return this.notSupported('deleteLocation');
  }
  deleteAllLocations(): Promise<void> {
    return this.notSupported('deleteAllLocations');
  }
  getCurrentLocation(_options?: GetCurrentLocationOptions): Promise<BackgroundLocation> {
    return this.notSupported('getCurrentLocation');
  }
  getLogEntries(_options: GetLogEntriesOptions): Promise<LogEntriesResult> {
    return this.notSupported('getLogEntries');
  }
  startTask(): Promise<StartTaskResult> {
    return this.notSupported('startTask');
  }
  endTask(_options: EndTaskOptions): Promise<void> {
    return this.notSupported('endTask');
  }
  forceSync(): Promise<void> {
    return this.notSupported('forceSync');
  }
  registerHeadlessTask(_options: RegisterHeadlessTaskOptions): Promise<void> {
    return this.notSupported('registerHeadlessTask');
  }
  addEventListener(): Promise<void> {
    return Promise.resolve();
  }
  removeEventListener(): Promise<void> {
    return Promise.resolve();
  }
}
