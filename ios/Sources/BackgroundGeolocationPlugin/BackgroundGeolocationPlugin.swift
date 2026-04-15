//
//  BackgroundGeolocationPlugin.swift
//
//  Capacitor port of cordova-background-geolocation-plugin v2.3.3.
//
//  This Swift class is a thin bridge over MAURBackgroundGeolocationFacade
//  (vendored from the Cordova plugin's ios/common/BackgroundGeolocation tree
//  and exposed via the BackgroundGeolocationPluginObjC umbrella header).
//
//  The Capacitor plugin name MUST remain "BackgroundGeolocation" so that
//  OutSystems consumer code that previously called
//    cordova.exec(..., "BackgroundGeolocation", "<method>", [...])
//  can be transparently dispatched by an OS-level JS wrapper.
//

import Foundation
import UIKit
import Capacitor
import UserNotifications
import BackgroundGeolocationPluginObjC

@objc(BackgroundGeolocationPlugin)
public class BackgroundGeolocationPlugin: CAPPlugin, MAURProviderDelegate, UNUserNotificationCenterDelegate {

    private var facade: MAURBackgroundGeolocationFacade?
    private var config: MAURConfig?

    // Event names — kept identical to Cordova for parity
    private static let LOCATION_EVENT = "location"
    private static let STATIONARY_EVENT = "stationary"
    private static let ACTIVITY_EVENT = "activity"
    private static let FOREGROUND_EVENT = "foreground"
    private static let BACKGROUND_EVENT = "background"
    private static let AUTHORIZATION_EVENT = "authorization"
    private static let START_EVENT = "start"
    private static let STOP_EVENT = "stop"
    private static let ABORT_REQUESTED_EVENT = "abort_requested"
    private static let HTTP_AUTHORIZATION_EVENT = "http_authorization"
    private static let ERROR_EVENT = "error"

    private static let TAG = "BackgroundGeolocationPlugin"

    public override func load() {
        super.load()
        let f = MAURBackgroundGeolocationFacade()
        f.delegate = self
        facade = f

        let nc = NotificationCenter.default
        nc.addObserver(self, selector: #selector(onAppPause(_:)),
                       name: UIApplication.didEnterBackgroundNotification, object: nil)
        nc.addObserver(self, selector: #selector(onAppResume(_:)),
                       name: UIApplication.willEnterForegroundNotification, object: nil)
        nc.addObserver(self, selector: #selector(onAppTerminate(_:)),
                       name: UIApplication.willTerminateNotification, object: nil)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Lifecycle observers

    @objc private func onAppResume(_ notification: Notification) {
        // MAURForegroundMode = 1
        if let mode = MAUROperationalMode(rawValue: 1) {
            facade?.switchMode(mode)
        }
        notifyListeners(BackgroundGeolocationPlugin.FOREGROUND_EVENT, data: [:])
    }

    @objc private func onAppPause(_ notification: Notification) {
        // MAURBackgroundMode = 0
        if let mode = MAUROperationalMode(rawValue: 0) {
            facade?.switchMode(mode)
        }
        notifyListeners(BackgroundGeolocationPlugin.BACKGROUND_EVENT, data: [:])
    }

    @objc private func onAppTerminate(_ notification: Notification) {
        facade?.onAppTerminate()
    }

    // MARK: - Plugin methods (1:1 with Cordova actions)

    @objc func configure(_ call: CAPPluginCall) {
        DispatchQueue.global(qos: .background).async { [weak self] in
            guard let self = self, let facade = self.facade else {
                call.reject("Plugin not initialized")
                return
            }
            // Accept {options: {...}} or fall back to the call data itself
            let dict: [String: Any] = call.getObject("options") ?? [:]
            let cfg = MAURConfig.fromDictionary(dict)
            guard cfg != nil else {
                call.reject("Invalid configuration")
                return
            }
            let config = cfg!
            self.config = config
            do {
                try facade.configure(config)
                call.resolve()
            } catch let err as NSError {
                self.reject(call, error: err, fallback: "Configuration error")
            }
        }
    }

    @objc func start(_ call: CAPPluginCall) {
        DispatchQueue.global(qos: .background).async { [weak self] in
            guard let self = self, let facade = self.facade else {
                call.reject("Plugin not initialized")
                return
            }
            do {
                try facade.start()
                self.notifyListeners(BackgroundGeolocationPlugin.START_EVENT, data: [:])
                call.resolve()
            } catch let err as NSError {
                self.sendError(err)
                self.reject(call, error: err, fallback: "Start failed")
            }
        }
    }

    @objc func stop(_ call: CAPPluginCall) {
        DispatchQueue.global(qos: .background).async { [weak self] in
            guard let self = self, let facade = self.facade else {
                call.reject("Plugin not initialized")
                return
            }
            do {
                try facade.stop()
                self.notifyListeners(BackgroundGeolocationPlugin.STOP_EVENT, data: [:])
                call.resolve()
            } catch let err as NSError {
                self.sendError(err)
                self.reject(call, error: err, fallback: "Stop failed")
            }
        }
    }

    @objc func switchMode(_ call: CAPPluginCall) {
        DispatchQueue.global(qos: .background).async { [weak self] in
            guard let self = self, let facade = self.facade else {
                call.reject("Plugin not initialized")
                return
            }
            let modeRaw = call.getInt("mode") ?? 0
            // MAUROperationalMode is NS_ENUM(NSInteger). Bridged via rawValue
            // init to avoid any uncertainty in Swift case-name prefix stripping.
            guard let mode = MAUROperationalMode(rawValue: modeRaw) else {
                call.reject("Invalid mode: \(modeRaw)")
                return
            }
            facade.switchMode(mode)
            call.resolve()
        }
    }

    @objc func getConfig(_ call: CAPPluginCall) {
        DispatchQueue.global(qos: .background).async { [weak self] in
            guard let self = self, let facade = self.facade else {
                call.reject("Plugin not initialized")
                return
            }
            let cfg = facade.getConfig()
            let dict = (cfg?.toDictionary() as? [String: Any]) ?? [:]
            call.resolve(dict)
            _ = self
        }
    }

    @objc func checkStatus(_ call: CAPPluginCall) {
        DispatchQueue.global(qos: .background).async { [weak self] in
            guard let self = self, let facade = self.facade else {
                call.reject("Plugin not initialized")
                return
            }
            let isRunning = facade.isStarted()
            let locationServicesEnabled = facade.locationServicesEnabled()
            let authorizationStatus = facade.authorizationStatus()
            call.resolve([
                "isRunning": isRunning,
                "hasPermissions": locationServicesEnabled,           // @deprecated, kept for parity
                "locationServicesEnabled": locationServicesEnabled,
                "authorization": authorizationStatus.rawValue
            ])
            _ = self
        }
    }

    @objc func getStationaryLocation(_ call: CAPPluginCall) {
        DispatchQueue.global(qos: .background).async { [weak self] in
            guard let self = self, let facade = self.facade else {
                call.reject("Plugin not initialized")
                return
            }
            if let stationary = facade.getStationaryLocation() {
                let dict = (stationary.toDictionary() as? [String: Any]) ?? [:]
                call.resolve(dict)
            } else {
                call.resolve()
            }
            _ = self
        }
    }

    @objc func isLocationEnabled(_ call: CAPPluginCall) {
        DispatchQueue.global(qos: .background).async { [weak self] in
            guard let self = self, let facade = self.facade else {
                call.reject("Plugin not initialized")
                return
            }
            call.resolve(["value": facade.locationServicesEnabled() ? 1 : 0])
            _ = self
        }
    }

    @objc func showAppSettings(_ call: CAPPluginCall) {
        DispatchQueue.global(qos: .background).async { [weak self] in
            self?.facade?.showAppSettings()
            call.resolve()
        }
    }

    @objc func showLocationSettings(_ call: CAPPluginCall) {
        DispatchQueue.global(qos: .background).async { [weak self] in
            self?.facade?.showLocationSettings()
            call.resolve()
        }
    }

    @objc func getLocations(_ call: CAPPluginCall) {
        DispatchQueue.global(qos: .background).async { [weak self] in
            guard let self = self, let facade = self.facade else {
                call.reject("Plugin not initialized")
                return
            }
            let locations = facade.getLocations() as? [MAURLocation] ?? []
            let result = locations.map { ($0.toDictionaryWithId() as? [String: Any]) ?? [:] }
            call.resolve(["locations": result])
            _ = self
        }
    }

    @objc func getValidLocations(_ call: CAPPluginCall) {
        DispatchQueue.global(qos: .background).async { [weak self] in
            guard let self = self, let facade = self.facade else {
                call.reject("Plugin not initialized")
                return
            }
            let locations = facade.getValidLocations() as? [MAURLocation] ?? []
            let result = locations.map { ($0.toDictionaryWithId() as? [String: Any]) ?? [:] }
            call.resolve(["locations": result])
            _ = self
        }
    }

    @objc func getValidLocationsAndDelete(_ call: CAPPluginCall) {
        DispatchQueue.global(qos: .background).async { [weak self] in
            guard let self = self, let facade = self.facade else {
                call.reject("Plugin not initialized")
                return
            }
            let locations = facade.getValidLocationsAndDelete() as? [MAURLocation] ?? []
            let result = locations.map { ($0.toDictionaryWithId() as? [String: Any]) ?? [:] }
            call.resolve(["locations": result])
            _ = self
        }
    }

    @objc func deleteLocation(_ call: CAPPluginCall) {
        DispatchQueue.global(qos: .background).async { [weak self] in
            guard let self = self, let facade = self.facade else {
                call.reject("Plugin not initialized")
                return
            }
            guard let locId = call.getInt("locationId") else {
                call.reject("locationId is required")
                return
            }
            do {
                try facade.deleteLocation(NSNumber(value: locId))
                call.resolve()
            } catch let err as NSError {
                self.reject(call, error: err, fallback: "Delete location failed")
            }
        }
    }

    @objc func deleteAllLocations(_ call: CAPPluginCall) {
        DispatchQueue.global(qos: .background).async { [weak self] in
            guard let self = self, let facade = self.facade else {
                call.reject("Plugin not initialized")
                return
            }
            do {
                try facade.deleteAllLocations()
                call.resolve()
            } catch let err as NSError {
                self.reject(call, error: err, fallback: "Delete all locations failed")
            }
        }
    }

    @objc func getCurrentLocation(_ call: CAPPluginCall) {
        DispatchQueue.global(qos: .background).async { [weak self] in
            guard let self = self, let facade = self.facade else {
                call.reject("Plugin not initialized")
                return
            }
            let timeout = Int32(call.getInt("timeout") ?? Int(Int32.max))
            let maximumAge = call.getInt("maximumAge") ?? Int.max
            let highAccuracy = call.getBool("enableHighAccuracy") ?? false
            do {
                let location = try facade.getCurrentLocation(timeout,
                                                             maximumAge: maximumAge,
                                                             enableHighAccuracy: highAccuracy)
                let dict = (location.toDictionary() as? [String: Any]) ?? [:]
                call.resolve(dict)
            } catch let err as NSError {
                self.reject(call, error: err, fallback: "Get current location failed")
            }
        }
    }

    @objc func getLogEntries(_ call: CAPPluginCall) {
        DispatchQueue.global(qos: .background).async { [weak self] in
            guard let self = self, let facade = self.facade else {
                call.reject("Plugin not initialized")
                return
            }
            let limit = call.getInt("limit") ?? 100
            let offset = call.getInt("offset") ?? 0
            let minLevel = call.getString("minLevel") ?? "DEBUG"
            let logs = facade.getLogEntries(limit, fromLogEntryId: offset,
                                            minLogLevelFromString: minLevel) ?? []
            call.resolve(["entries": logs])
            _ = self
        }
    }

    @objc func startTask(_ call: CAPPluginCall) {
        let taskKey = MAURBackgroundTaskManager.sharedTasks().beginTask()
        call.resolve(["taskKey": taskKey])
    }

    @objc func endTask(_ call: CAPPluginCall) {
        if let key = call.getInt("taskKey") {
            MAURBackgroundTaskManager.sharedTasks().endTask(withKey: UInt(key))
        }
        call.resolve()
    }

    @objc func forceSync(_ call: CAPPluginCall) {
        facade?.forceSync()
        call.resolve()
    }

    /**
     Android-only in the Cordova plugin. Kept here as a no-op so that
     cross-platform consumer code does not error if it dispatches to iOS.
     */
    @objc func registerHeadlessTask(_ call: CAPPluginCall) {
        call.resolve()
    }

    /**
     Cordova internal: registered an event-pump callback. In Capacitor we
     use addListener so this is a no-op kept only so that legacy consumer
     code or test scripts that explicitly call it do not error.
     */
    @objc func addEventListener(_ call: CAPPluginCall) {
        call.resolve()
    }

    @objc func removeEventListener(_ call: CAPPluginCall) {
        call.resolve()
    }

    // MARK: - MAURProviderDelegate

    public func onAuthorizationChanged(_ authStatus: MAURLocationAuthorizationStatus) {
        notifyListeners(BackgroundGeolocationPlugin.AUTHORIZATION_EVENT,
                        data: ["payload": authStatus.rawValue])
    }

    public func onLocationChanged(_ location: MAURLocation!) {
        let dict = (location?.toDictionaryWithId() as? [String: Any]) ?? [:]
        notifyListeners(BackgroundGeolocationPlugin.LOCATION_EVENT,
                        data: ["payload": dict])
    }

    public func onStationaryChanged(_ location: MAURLocation!) {
        let dict = (location?.toDictionaryWithId() as? [String: Any]) ?? [:]
        notifyListeners(BackgroundGeolocationPlugin.STATIONARY_EVENT,
                        data: ["payload": dict])
    }

    public func onLocationPause() {
        notifyListeners(BackgroundGeolocationPlugin.STOP_EVENT, data: [:])
    }

    public func onLocationResume() {
        notifyListeners(BackgroundGeolocationPlugin.START_EVENT, data: [:])
    }

    public func onActivityChanged(_ activity: MAURActivity!) {
        let dict = (activity?.toDictionary() as? [String: Any]) ?? [:]
        notifyListeners(BackgroundGeolocationPlugin.ACTIVITY_EVENT,
                        data: ["payload": dict])
    }

    public func onAbortRequested() {
        notifyListeners(BackgroundGeolocationPlugin.ABORT_REQUESTED_EVENT, data: ["payload": 0])
    }

    public func onHttpAuthorization() {
        notifyListeners(BackgroundGeolocationPlugin.HTTP_AUTHORIZATION_EVENT, data: [:])
    }

    public func onError(_ error: Error!) {
        sendError(error as NSError)
    }

    // MARK: - Helpers

    private func sendError(_ error: NSError) {
        notifyListeners(BackgroundGeolocationPlugin.ERROR_EVENT,
                        data: errorDict(error))
    }

    private func errorDict(_ error: NSError?) -> [String: Any] {
        guard let error = error else { return [:] }
        var msg = error.localizedDescription
        if msg.isEmpty, let underlying = error.userInfo[NSUnderlyingErrorKey] as? NSError {
            msg = underlying.localizedDescription
        }
        return ["code": error.code, "message": msg]
    }

    private func reject(_ call: CAPPluginCall, error: NSError?, fallback: String) {
        let dict = errorDict(error)
        call.reject(error?.localizedDescription ?? fallback,
                    String(error?.code ?? -1), error, dict)
    }
}
