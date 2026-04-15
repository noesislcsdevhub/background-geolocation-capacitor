/*
 Capacitor port of cordova-background-geolocation-plugin v2.3.3 (haylltd fork).

 This class is a thin bridge that delegates to the original
 BackgroundGeolocationFacade. The vendored com.marianhello.bgloc.* and
 com.tenforwardconsulting.bgloc.cordova.* trees are unchanged from the
 Cordova plugin and remain the source of truth for runtime behavior.

 The Capacitor plugin name MUST remain "BackgroundGeolocation" so that
 OutSystems consumer code that previously called
   cordova.exec(..., "BackgroundGeolocation", "<action>", [...])
 can be transparently dispatched to either the Cordova or Capacitor
 runtime by an OS-level JS wrapper.
*/

package com.noesis.backgroundgeolocation;

import android.app.Activity;
import android.content.Context;

import com.getcapacitor.JSArray;
import com.getcapacitor.JSObject;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;

import com.marianhello.bgloc.BackgroundGeolocationFacade;
import com.marianhello.bgloc.Config;
import com.marianhello.bgloc.PluginDelegate;
import com.marianhello.bgloc.PluginException;
import com.marianhello.bgloc.cordova.ConfigMapper;
import com.marianhello.bgloc.cordova.PluginRegistry;
import com.marianhello.bgloc.cordova.headless.JsEvaluatorTaskRunner;
import com.marianhello.bgloc.data.BackgroundActivity;
import com.marianhello.bgloc.data.BackgroundLocation;
import com.marianhello.logging.LogEntry;
import com.marianhello.logging.LoggerManager;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.util.Collection;

@CapacitorPlugin(name = "BackgroundGeolocation")
public class BackgroundGeolocationPlugin extends Plugin implements PluginDelegate {

    // Event names — kept identical to Cordova for parity
    public static final String LOCATION_EVENT = "location";
    public static final String STATIONARY_EVENT = "stationary";
    public static final String ACTIVITY_EVENT = "activity";
    public static final String FOREGROUND_EVENT = "foreground";
    public static final String BACKGROUND_EVENT = "background";
    public static final String AUTHORIZATION_EVENT = "authorization";
    public static final String START_EVENT = "start";
    public static final String STOP_EVENT = "stop";
    public static final String ABORT_REQUESTED_EVENT = "abort_requested";
    public static final String HTTP_AUTHORIZATION_EVENT = "http_authorization";
    public static final String ERROR_EVENT = "error";

    private BackgroundGeolocationFacade facade;
    private org.slf4j.Logger logger;

    @Override
    public void load() {
        super.load();
        logger = LoggerManager.getLogger(BackgroundGeolocationPlugin.class);
        facade = new BackgroundGeolocationFacade(getContext(), this);
        facade.resume();
    }

    @Override
    protected void handleOnPause() {
        super.handleOnPause();
        if (facade != null) {
            facade.pause();
        }
        notifyListeners(BACKGROUND_EVENT, new JSObject());
    }

    @Override
    protected void handleOnResume() {
        super.handleOnResume();
        if (facade != null) {
            facade.resume();
        }
        notifyListeners(FOREGROUND_EVENT, new JSObject());
    }

    @Override
    protected void handleOnDestroy() {
        if (facade != null) {
            facade.destroy();
        }
        super.handleOnDestroy();
    }

    // ---------------------------------------------------------------------
    // Plugin methods (1:1 with Cordova actions)
    // ---------------------------------------------------------------------

    @PluginMethod
    public void configure(final PluginCall call) {
        runInBackground(new Runnable() {
            @Override
            public void run() {
                try {
                    JSObject configObj = call.getObject("options");
                    if (configObj == null) {
                        // Cordova passed config as the first positional arg.
                        // Capacitor consumers can also pass it under any key
                        // by sending the whole call data as the config.
                        configObj = new JSObject(call.getData().toString());
                    }
                    Config config = ConfigMapper.fromJSONObject(configObj);
                    facade.configure(config);
                    call.resolve();
                } catch (JSONException e) {
                    rejectWithCode(call, "Configuration error", e, PluginException.CONFIGURE_ERROR);
                } catch (PluginException e) {
                    rejectWithPluginException(call, e);
                }
            }
        });
    }

    @PluginMethod
    public void start(final PluginCall call) {
        runInBackground(new Runnable() {
            @Override
            public void run() {
                facade.start();
                call.resolve();
            }
        });
    }

    @PluginMethod
    public void stop(final PluginCall call) {
        runInBackground(new Runnable() {
            @Override
            public void run() {
                facade.stop();
                call.resolve();
            }
        });
    }

    @PluginMethod
    public void switchMode(final PluginCall call) {
        try {
            int mode = call.getInt("mode", -1);
            if (mode < 0) {
                // Fall back to first array element for parity with cordova.exec(...,[mode])
                JSArray args = call.getArray("options");
                if (args != null && args.length() > 0) {
                    mode = args.getInt(0);
                }
            }
            facade.switchMode(mode);
            call.resolve();
        } catch (JSONException e) {
            rejectWithCode(call, "Switch mode error", e, PluginException.JSON_ERROR);
        }
    }

    @PluginMethod
    public void isLocationEnabled(final PluginCall call) {
        try {
            boolean enabled = facade.locationServicesEnabled();
            JSObject ret = new JSObject();
            ret.put("value", enabled ? 1 : 0);
            call.resolve(ret);
        } catch (PluginException e) {
            rejectWithPluginException(call, e);
        }
    }

    @PluginMethod
    public void showLocationSettings(final PluginCall call) {
        BackgroundGeolocationFacade.showLocationSettings(getContext());
        call.resolve();
    }

    @PluginMethod
    public void showAppSettings(final PluginCall call) {
        BackgroundGeolocationFacade.showAppSettings(getContext());
        call.resolve();
    }

    @PluginMethod
    public void getStationaryLocation(final PluginCall call) {
        try {
            BackgroundLocation stationaryLocation = facade.getStationaryLocation();
            if (stationaryLocation != null) {
                JSObject result = JSObject.fromJSONObject(stationaryLocation.toJSONObject());
                call.resolve(result);
            } else {
                call.resolve();
            }
        } catch (JSONException e) {
            rejectWithCode(call, "Getting stationary location failed", e, PluginException.JSON_ERROR);
        }
    }

    @PluginMethod
    public void getLocations(final PluginCall call) {
        runInBackground(new Runnable() {
            @Override
            public void run() {
                try {
                    JSObject ret = new JSObject();
                    ret.put("locations", getAllLocationsArray());
                    call.resolve(ret);
                } catch (JSONException e) {
                    rejectWithCode(call, "Converting locations to JSON failed", e, PluginException.JSON_ERROR);
                }
            }
        });
    }

    @PluginMethod
    public void getValidLocations(final PluginCall call) {
        runInBackground(new Runnable() {
            @Override
            public void run() {
                try {
                    JSObject ret = new JSObject();
                    ret.put("locations", getValidLocationsArray());
                    call.resolve(ret);
                } catch (JSONException e) {
                    rejectWithCode(call, "Converting locations to JSON failed", e, PluginException.JSON_ERROR);
                }
            }
        });
    }

    @PluginMethod
    public void getValidLocationsAndDelete(final PluginCall call) {
        runInBackground(new Runnable() {
            @Override
            public void run() {
                try {
                    JSObject ret = new JSObject();
                    ret.put("locations", getValidLocationsAndDeleteArray());
                    call.resolve(ret);
                } catch (JSONException e) {
                    rejectWithCode(call, "Converting locations to JSON failed", e, PluginException.JSON_ERROR);
                }
            }
        });
    }

    @PluginMethod
    public void deleteLocation(final PluginCall call) {
        runInBackground(new Runnable() {
            @Override
            public void run() {
                Long locationId = null;
                try {
                    if (call.hasOption("locationId")) {
                        locationId = call.getLong("locationId");
                    } else {
                        // Cordova-style positional fallback
                        JSArray args = call.getArray("options");
                        if (args != null && args.length() > 0) {
                            locationId = args.getLong(0);
                        }
                    }
                    if (locationId == null) {
                        call.reject("locationId is required");
                        return;
                    }
                    facade.deleteLocation(locationId);
                    call.resolve();
                } catch (JSONException e) {
                    rejectWithCode(call, "Delete location failed", e, PluginException.JSON_ERROR);
                }
            }
        });
    }

    @PluginMethod
    public void deleteAllLocations(final PluginCall call) {
        runInBackground(new Runnable() {
            @Override
            public void run() {
                facade.deleteAllLocations();
                call.resolve();
            }
        });
    }

    @PluginMethod
    public void getCurrentLocation(final PluginCall call) {
        runInBackground(new Runnable() {
            @Override
            public void run() {
                int timeout = call.getInt("timeout", Integer.MAX_VALUE);
                long maximumAge;
                Long maxAgeBox = call.getLong("maximumAge");
                maximumAge = (maxAgeBox != null) ? maxAgeBox : Long.MAX_VALUE;
                boolean enableHighAccuracy = call.getBoolean("enableHighAccuracy", false);
                try {
                    BackgroundLocation location = facade.getCurrentLocation(timeout, maximumAge, enableHighAccuracy);
                    JSObject result = JSObject.fromJSONObject(location.toJSONObject());
                    call.resolve(result);
                } catch (JSONException e) {
                    rejectWithCode(call, e.getMessage(), e, 2);
                } catch (PluginException e) {
                    rejectWithPluginException(call, e);
                }
            }
        });
    }

    @PluginMethod
    public void getConfig(final PluginCall call) {
        runInBackground(new Runnable() {
            @Override
            public void run() {
                try {
                    Config config = facade.getConfig();
                    JSObject result = JSObject.fromJSONObject(ConfigMapper.toJSONObject(config));
                    call.resolve(result);
                } catch (JSONException e) {
                    rejectWithCode(call, "Error getting config", e, PluginException.JSON_ERROR);
                }
            }
        });
    }

    @PluginMethod
    public void getLogEntries(final PluginCall call) {
        runInBackground(new Runnable() {
            @Override
            public void run() {
                try {
                    int limit = call.getInt("limit", 100);
                    int offset = call.getInt("offset", 0);
                    String minLevel = call.getString("minLevel", "DEBUG");
                    JSObject ret = new JSObject();
                    ret.put("entries", getLogsArray(limit, offset, minLevel));
                    call.resolve(ret);
                } catch (Exception e) {
                    rejectWithCode(call, "Getting logs failed", e, PluginException.SERVICE_ERROR);
                }
            }
        });
    }

    @PluginMethod
    public void checkStatus(final PluginCall call) {
        runInBackground(new Runnable() {
            @Override
            public void run() {
                try {
                    JSObject json = new JSObject();
                    json.put("isRunning", facade.isRunning());
                    json.put("hasPermissions", facade.hasPermissions()); // @deprecated, kept for parity
                    json.put("locationServicesEnabled", facade.locationServicesEnabled());
                    json.put("authorization", facade.getAuthorizationStatus());
                    call.resolve(json);
                } catch (Exception e) {
                    rejectWithCode(call, "Checking status failed", e, PluginException.SERVICE_ERROR);
                }
            }
        });
    }

    @PluginMethod
    public void startTask(final PluginCall call) {
        // Cordova returned a fake taskKey of 1 — this plugin uses the OS-managed
        // foreground service so there is no real task tracking on Android.
        JSObject ret = new JSObject();
        ret.put("taskKey", 1);
        call.resolve(ret);
    }

    @PluginMethod
    public void endTask(final PluginCall call) {
        call.resolve();
    }

    /**
     * Android-only. iOS does not implement registerHeadlessTask in the
     * Cordova plugin and the Capacitor port preserves that asymmetry.
     */
    @PluginMethod
    public void registerHeadlessTask(final PluginCall call) {
        try {
            String taskFn = call.getString("task");
            if (taskFn == null) {
                JSArray args = call.getArray("options");
                if (args != null && args.length() > 0) {
                    taskFn = args.getString(0);
                }
            }
            if (taskFn == null) {
                call.reject("Headless task function source is required");
                return;
            }
            PluginRegistry.getInstance().registerHeadlessTask(taskFn);
            facade.registerHeadlessTask(JsEvaluatorTaskRunner.class.getName());
            call.resolve();
        } catch (Exception e) {
            rejectWithCode(call, "Registering headless task failed", e, PluginException.JSON_ERROR);
        }
    }

    @PluginMethod
    public void forceSync(final PluginCall call) {
        facade.forceSync();
        call.resolve();
    }

    /**
     * Cordova internal: registered an event-pump callback. In Capacitor we
     * use addListener so this is a no-op kept only so that legacy consumer
     * code or test scripts that explicitly call it do not error.
     */
    @PluginMethod
    public void addEventListener(final PluginCall call) {
        call.resolve();
    }

    /**
     * iOS-only in the Cordova plugin. Kept here for cross-platform symmetry
     * since Capacitor consumers can call removeAllListeners() instead.
     */
    @PluginMethod
    public void removeEventListener(final PluginCall call) {
        call.resolve();
    }

    // ---------------------------------------------------------------------
    // PluginDelegate — events from the facade. Routed to notifyListeners.
    // ---------------------------------------------------------------------

    @Override
    public void onAuthorizationChanged(int authStatus) {
        JSObject data = new JSObject();
        data.put("payload", authStatus);
        notifyListeners(AUTHORIZATION_EVENT, data);
    }

    @Override
    public void onLocationChanged(BackgroundLocation location) {
        try {
            JSObject data = new JSObject();
            data.put("payload", JSObject.fromJSONObject(location.toJSONObjectWithId()));
            notifyListeners(LOCATION_EVENT, data);
        } catch (JSONException e) {
            sendErrorEvent(new PluginException(e.getMessage(), PluginException.JSON_ERROR));
        }
    }

    @Override
    public void onStationaryChanged(BackgroundLocation location) {
        try {
            JSObject data = new JSObject();
            data.put("payload", JSObject.fromJSONObject(location.toJSONObjectWithId()));
            notifyListeners(STATIONARY_EVENT, data);
        } catch (JSONException e) {
            sendErrorEvent(new PluginException(e.getMessage(), PluginException.JSON_ERROR));
        }
    }

    @Override
    public void onActivityChanged(BackgroundActivity activity) {
        try {
            JSObject data = new JSObject();
            data.put("payload", JSObject.fromJSONObject(activity.toJSONObject()));
            notifyListeners(ACTIVITY_EVENT, data);
        } catch (JSONException e) {
            sendErrorEvent(new PluginException(e.getMessage(), PluginException.JSON_ERROR));
        }
    }

    @Override
    public void onServiceStatusChanged(int status) {
        switch (status) {
            case BackgroundGeolocationFacade.SERVICE_STARTED:
                notifyListeners(START_EVENT, new JSObject());
                return;
            case BackgroundGeolocationFacade.SERVICE_STOPPED:
                notifyListeners(STOP_EVENT, new JSObject());
                return;
        }
    }

    @Override
    public void onAbortRequested() {
        JSObject data = new JSObject();
        data.put("payload", 0);
        notifyListeners(ABORT_REQUESTED_EVENT, data);
    }

    @Override
    public void onHttpAuthorization() {
        notifyListeners(HTTP_AUTHORIZATION_EVENT, new JSObject());
    }

    @Override
    public void onError(PluginException e) {
        sendErrorEvent(e);
    }

    private void sendErrorEvent(PluginException e) {
        JSObject data = new JSObject();
        data.put("code", e.getCode());
        data.put("message", e.getMessage());
        notifyListeners(ERROR_EVENT, data);
    }

    // ---------------------------------------------------------------------
    // Helpers
    // ---------------------------------------------------------------------

    @Override
    public Context getContext() {
        return super.getContext().getApplicationContext();
    }

    private void runInBackground(Runnable runnable) {
        new Thread(runnable).start();
    }

    private JSONArray getAllLocationsArray() throws JSONException {
        JSONArray jsonLocationsArray = new JSONArray();
        Collection<BackgroundLocation> locations = facade.getLocations();
        for (BackgroundLocation location : locations) {
            jsonLocationsArray.put(location.toJSONObjectWithId());
        }
        return jsonLocationsArray;
    }

    private JSONArray getValidLocationsArray() throws JSONException {
        JSONArray jsonLocationsArray = new JSONArray();
        Collection<BackgroundLocation> locations = facade.getValidLocations();
        for (BackgroundLocation location : locations) {
            jsonLocationsArray.put(location.toJSONObjectWithId());
        }
        return jsonLocationsArray;
    }

    private JSONArray getValidLocationsAndDeleteArray() throws JSONException {
        JSONArray jsonLocationsArray = new JSONArray();
        Collection<BackgroundLocation> locations = facade.getValidLocationsAndDelete();
        for (BackgroundLocation location : locations) {
            jsonLocationsArray.put(location.toJSONObjectWithId());
        }
        return jsonLocationsArray;
    }

    private JSONArray getLogsArray(Integer limit, int offset, String minLevel) throws Exception {
        JSONArray jsonLogsArray = new JSONArray();
        Collection<LogEntry> logEntries = facade.getLogEntries(limit, offset, minLevel);
        for (LogEntry logEntry : logEntries) {
            jsonLogsArray.put(logEntry.toJSONObject());
        }
        return jsonLogsArray;
    }

    private void rejectWithPluginException(PluginCall call, PluginException e) {
        if (logger != null) {
            logger.error("Plugin error: {}", e.getMessage());
        }
        JSObject data = new JSObject();
        data.put("code", e.getCode());
        if (e.getCause() != null) {
            JSObject cause = new JSObject();
            cause.put("message", e.getCause().getMessage());
            data.put("cause", cause);
        }
        call.reject(e.getMessage(), String.valueOf(e.getCode()), e, data);
    }

    private void rejectWithCode(PluginCall call, String message, Throwable cause, int code) {
        if (logger != null) {
            logger.error("{}: {}", message, cause != null ? cause.getMessage() : "(no cause)");
        }
        JSObject data = new JSObject();
        data.put("code", code);
        if (cause != null) {
            JSObject causeObj = new JSObject();
            causeObj.put("message", cause.getMessage());
            data.put("cause", causeObj);
        }
        call.reject(message, String.valueOf(code), cause instanceof Exception ? (Exception) cause : null, data);
    }
}
