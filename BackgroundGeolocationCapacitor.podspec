require 'json'

package = JSON.parse(File.read(File.join(__dir__, 'package.json')))

Pod::Spec.new do |s|
  s.name = 'BackgroundGeolocationCapacitor'
  s.version = package['version']
  s.summary = package['description']
  s.license = package['license']
  s.homepage = package['repository']['url']
  s.author = package['author']
  s.source = { :git => package['repository']['url'], :tag => s.version.to_s }

  s.ios.deployment_target = '14.0'
  s.swift_versions = ['5.1']

  # Source layout mirrors the SPM target structure. The vendored Cordova
  # plugin sources live under BackgroundGeolocationPluginObjC and are
  # compiled as ObjC; the Swift bridge lives under BackgroundGeolocationPlugin.
  s.source_files = [
    'ios/Sources/BackgroundGeolocationPlugin/**/*.{swift,h,m}',
    'ios/Sources/BackgroundGeolocationPluginObjC/**/*.{h,m}'
  ]

  # Public headers — let CocoaPods see every vendored header so #imports resolve
  s.public_header_files = 'ios/Sources/BackgroundGeolocationPluginObjC/include/*.h'

  s.frameworks = [
    'CoreLocation',
    'CoreMotion',
    'SystemConfiguration',
    'AudioToolbox',
    'AVFoundation',
    'UserNotifications'
  ]
  s.libraries = ['sqlite3']

  s.dependency 'Capacitor'

  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'HEADER_SEARCH_PATHS' => '"$(PODS_TARGET_SRCROOT)/ios/Sources/BackgroundGeolocationPluginObjC/include"',
    'CLANG_ENABLE_MODULES' => 'YES'
  }
end
