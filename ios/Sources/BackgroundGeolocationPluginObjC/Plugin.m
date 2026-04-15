#import <Foundation/Foundation.h>
#import <Capacitor/Capacitor.h>

// Capacitor plugin name MUST remain "BackgroundGeolocation" so that
// OutSystems consumer code that previously called
//   cordova.exec(..., "BackgroundGeolocation", "<method>", [...])
// can be transparently dispatched to either runtime by an OS-level wrapper.

CAP_PLUGIN(BackgroundGeolocationPlugin, "BackgroundGeolocation",
    CAP_PLUGIN_METHOD(configure, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(start, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(stop, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(switchMode, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(getConfig, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(checkStatus, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(getStationaryLocation, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(isLocationEnabled, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(showAppSettings, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(showLocationSettings, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(getLocations, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(getValidLocations, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(getValidLocationsAndDelete, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(deleteLocation, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(deleteAllLocations, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(getCurrentLocation, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(getLogEntries, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(startTask, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(endTask, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(forceSync, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(registerHeadlessTask, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(addEventListener, CAPPluginReturnPromise);
    CAP_PLUGIN_METHOD(removeEventListener, CAPPluginReturnPromise);
)
