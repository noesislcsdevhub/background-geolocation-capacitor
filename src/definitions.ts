import type { PluginListenerHandle } from '@capacitor/core';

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
} as const;

export const OperationalMode = {
  BACKGROUND_MODE: 0,
  FOREGROUND_MODE: 1,
} as const;

export const AuthorizationStatus = {
  NOT_AUTHORIZED: 0,
  AUTHORIZED: 1,
  AUTHORIZED_FOREGROUND: 2,
} as const;

export const Accuracy = {
  HIGH_ACCURACY: 0,
  MEDIUM_ACCURACY: 100,
  LOW_ACCURACY: 1000,
  PASSIVE_ACCURACY: 10000,
} as const;

export const LogLevel = {
  ERROR: 'ERROR',
  WARN: 'WARN',
  INFO: 'INFO',
  DEBUG: 'DEBUG',
  TRACE: 'TRACE',
} as const;

export const ErrorCode = {
  PERMISSION_DENIED: 1,
  LOCATION_UNAVAILABLE: 2,
  TIMEOUT: 3,
} as const;

// =============================================================================
// CONFIG
// =============================================================================

export interface BackgroundGeolocationConfig {
  locationProvider?: number;
  desiredAccuracy?: number;
  stationaryRadius?: number;
  distanceFilter?: number;
  debug?: boolean;
  startOnBoot?: boolean;
  startForeground?: boolean;
  stopOnTerminate?: boolean;
  stopOnStillActivity?: boolean;
  notificationsEnabled?: boolean;
  interval?: number;
  fastestInterval?: number;
  activitiesInterval?: number;
  url?: string;
  syncUrl?: string;
  syncThreshold?: number;
  httpHeaders?: Record<string, string>;
  maxLocations?: number;
  postTemplate?: Record<string, unknown> | unknown[];
  notificationTitle?: string;
  notificationText?: string;
  notificationIconColor?: string;
  notificationIconLarge?: string;
  notificationIconSmall?: string;
  notificationsChannelName?: string;
  saveBatteryOnBackground?: boolean;
  pauseLocationUpdates?: boolean;
  activityType?: string;
  [key: string]: unknown;
}

// =============================================================================
// LOCATION & ACTIVITY DATA
// =============================================================================

export interface BackgroundLocation {
  id?: number;
  time?: number;
  latitude: number;
  longitude: number;
  accuracy?: number;
  speed?: number;
  altitude?: number;
  bearing?: number;
  isFromMockProvider?: boolean;
  mockLocationsEnabled?: boolean;
  locationProvider?: number;
  serviceProvider?: string;
  [key: string]: unknown;
}

export interface BackgroundActivity {
  type?: string;
  confidence?: number;
  [key: string]: unknown;
}

export interface PluginStatus {
  isRunning: boolean;
  /** @deprecated kept for parity with the Cordova plugin */
  hasPermissions: boolean;
  locationServicesEnabled: boolean;
  authorization: number;
}

export interface LogEntry {
  id?: number;
  context?: string;
  level?: string;
  message?: string;
  timestamp?: number;
  logger?: string;
  stackTrace?: string;
}

export interface PluginError {
  code: number;
  message: string;
  cause?: { message?: string };
}

// =============================================================================
// EVENT PAYLOADS
// =============================================================================

export interface LocationEvent {
  payload: BackgroundLocation;
}
export interface StationaryEvent {
  payload: BackgroundLocation;
}
export interface ActivityEvent {
  payload: BackgroundActivity;
}
export interface AuthorizationEvent {
  payload: number;
}
export interface AbortRequestedEvent {
  payload: number;
}
/** Plain notification — no payload. */
export type SimpleEvent = Record<string, never>;

// =============================================================================
// CALL ARGUMENTS
// =============================================================================

export interface ConfigureOptions {
  options: BackgroundGeolocationConfig;
}

export interface SwitchModeOptions {
  /** 0 = BACKGROUND_MODE, 1 = FOREGROUND_MODE */
  mode: number;
}

export interface DeleteLocationOptions {
  locationId: number;
}

export interface GetCurrentLocationOptions {
  timeout?: number;
  maximumAge?: number;
  enableHighAccuracy?: boolean;
}

export interface GetLogEntriesOptions {
  limit: number;
  offset?: number;
  /** ERROR | WARN | INFO | DEBUG | TRACE — defaults to DEBUG */
  minLevel?: string;
}

export interface RegisterHeadlessTaskOptions {
  /** JavaScript function source code as a string */
  task: string;
}

export interface EndTaskOptions {
  taskKey: number;
}

// =============================================================================
// CALL RETURN TYPES
// =============================================================================

export interface LocationsResult {
  locations: BackgroundLocation[];
}
export interface LogEntriesResult {
  entries: LogEntry[];
}
export interface IsLocationEnabledResult {
  /** 1 = enabled, 0 = disabled (kept as int for Cordova parity) */
  value: number;
}
export interface StartTaskResult {
  taskKey: number;
}

// =============================================================================
// PLUGIN INTERFACE
// =============================================================================

export interface BackgroundGeolocationPlugin {
  configure(options: ConfigureOptions): Promise<void>;
  start(): Promise<void>;
  stop(): Promise<void>;
  switchMode(options: SwitchModeOptions): Promise<void>;
  getConfig(): Promise<BackgroundGeolocationConfig>;
  checkStatus(): Promise<PluginStatus>;

  getStationaryLocation(): Promise<BackgroundLocation | void>;
  /** Android & iOS — returns 1/0. iOS implements via the same facade call. */
  isLocationEnabled(): Promise<IsLocationEnabledResult>;
  showAppSettings(): Promise<void>;
  showLocationSettings(): Promise<void>;

  getLocations(): Promise<LocationsResult>;
  getValidLocations(): Promise<LocationsResult>;
  getValidLocationsAndDelete(): Promise<LocationsResult>;
  deleteLocation(options: DeleteLocationOptions): Promise<void>;
  deleteAllLocations(): Promise<void>;
  getCurrentLocation(options?: GetCurrentLocationOptions): Promise<BackgroundLocation>;

  getLogEntries(options: GetLogEntriesOptions): Promise<LogEntriesResult>;

  startTask(): Promise<StartTaskResult>;
  endTask(options: EndTaskOptions): Promise<void>;

  forceSync(): Promise<void>;

  /**
   * Android-only. iOS resolves with no-op for cross-platform parity.
   * @platform android
   */
  registerHeadlessTask(options: RegisterHeadlessTaskOptions): Promise<void>;

  /** Cordova internal — no-op in Capacitor. Use addListener instead. */
  addEventListener(): Promise<void>;
  /** Cordova internal — no-op in Capacitor. Use removeAllListeners instead. */
  removeEventListener(): Promise<void>;

  // ---------------------------------------------------------------------------
  // Event listeners
  // ---------------------------------------------------------------------------

  addListener(eventName: 'location', listenerFunc: (event: LocationEvent) => void):
    Promise<PluginListenerHandle>;
  addListener(eventName: 'stationary', listenerFunc: (event: StationaryEvent) => void):
    Promise<PluginListenerHandle>;
  addListener(eventName: 'activity', listenerFunc: (event: ActivityEvent) => void):
    Promise<PluginListenerHandle>;
  addListener(eventName: 'authorization', listenerFunc: (event: AuthorizationEvent) => void):
    Promise<PluginListenerHandle>;
  addListener(eventName: 'abort_requested', listenerFunc: (event: AbortRequestedEvent) => void):
    Promise<PluginListenerHandle>;
  addListener(eventName: 'error', listenerFunc: (event: PluginError) => void):
    Promise<PluginListenerHandle>;
  addListener(
    eventName: 'start' | 'stop' | 'foreground' | 'background' | 'http_authorization',
    listenerFunc: (event: SimpleEvent) => void,
  ): Promise<PluginListenerHandle>;

  removeAllListeners(): Promise<void>;
}
