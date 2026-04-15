// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "BackgroundGeolocationCapacitor",
    platforms: [.iOS(.v14)],
    products: [
        .library(
            name: "BackgroundGeolocationCapacitor",
            targets: ["BackgroundGeolocationPlugin"])
    ],
    dependencies: [
        .package(url: "https://github.com/ionic-team/capacitor-swift-pm.git", from: "7.0.0")
    ],
    targets: [
        // ObjC target — Plugin.m + the entire vendored MAUR* / FMDB / CocoaLumberjack /
        // INTULocationManager / SOMotionDetector / ZIMSqlQueryBuilder / Reachability tree.
        // Public headers (everything the Swift bridge needs) are exposed via the
        // BackgroundGeolocationPluginObjC umbrella header.
        .target(
            name: "BackgroundGeolocationPluginObjC",
            dependencies: [
                .product(name: "Capacitor", package: "capacitor-swift-pm")
            ],
            path: "ios/Sources/BackgroundGeolocationPluginObjC",
            publicHeadersPath: "include",
            cSettings: [
                .headerSearchPath("include"),
                .headerSearchPath(".")
            ],
            linkerSettings: [
                .linkedFramework("CoreLocation"),
                .linkedFramework("CoreMotion"),
                .linkedFramework("SystemConfiguration"),
                .linkedFramework("AudioToolbox"),
                .linkedFramework("AVFoundation"),
                .linkedFramework("UserNotifications"),
                .linkedLibrary("sqlite3")
            ]
        ),

        // Swift target — the Capacitor bridge. Depends on the ObjC target so it
        // can `import BackgroundGeolocationPluginObjC` and call MAUR* APIs.
        .target(
            name: "BackgroundGeolocationPlugin",
            dependencies: [
                "BackgroundGeolocationPluginObjC",
                .product(name: "Capacitor", package: "capacitor-swift-pm"),
                .product(name: "Cordova", package: "capacitor-swift-pm")
            ],
            path: "ios/Sources/BackgroundGeolocationPlugin"
        )
    ]
)
