# @noesis/background-geolocation-capacitor

Capacitor port of [`cordova-background-geolocation-plugin`](https://github.com/haylltd/cordova-background-geolocation-plugin) v2.3.3 (haylltd fork).

This is a **port, not a redesign**. The vendored `com.marianhello.bgloc.*` (Android) and `MAUR*` (iOS) trees are unchanged from the Cordova plugin and remain the source of truth for runtime behavior. Only the bridge layer has been replaced.


## API surface

Identical to the Cordova plugin's method set:

| Method | Android | iOS |
| --- | --- | --- |
| `configure(options)` | ✅ | ✅ |
| `start()` | ✅ | ✅ |
| `stop()` | ✅ | ✅ |
| `switchMode({mode})` | ✅ | ✅ |
| `getConfig()` | ✅ | ✅ |
| `checkStatus()` | ✅ | ✅ |
| `getStationaryLocation()` | ✅ | ✅ |
| `isLocationEnabled()` | ✅ | ✅ |
| `showAppSettings()` | ✅ | ✅ |
| `showLocationSettings()` | ✅ | ✅ |
| `getLocations()` | ✅ | ✅ |
| `getValidLocations()` | ✅ | ✅ |
| `getValidLocationsAndDelete()` | ✅ | ✅ |
| `deleteLocation({locationId})` | ✅ | ✅ |
| `deleteAllLocations()` | ✅ | ✅ |
| `getCurrentLocation(options)` | ✅ | ✅ |
| `getLogEntries({limit, offset, minLevel})` | ✅ | ✅ |
| `startTask()` | ✅ (returns fake `taskKey: 1`) | ✅ |
| `endTask({taskKey})` | ✅ (no-op) | ✅ |
| `forceSync()` | ✅ | ✅ |
| `registerHeadlessTask({task})` | ✅ | no-op |
| `addEventListener()` | no-op | no-op |
| `removeEventListener()` | no-op | no-op |

