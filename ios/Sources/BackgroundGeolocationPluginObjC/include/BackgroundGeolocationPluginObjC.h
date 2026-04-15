//
//  BackgroundGeolocationPluginObjC.h
//
//  Umbrella header for the ObjC target. The Swift bridge imports this
//  module to gain access to the MAURBackgroundGeolocationFacade and
//  related types vendored from the original Cordova plugin.
//

#import <Foundation/Foundation.h>

// Public API types referenced by the Swift bridge
#import "MAURBackgroundGeolocationFacade.h"
#import "MAURBackgroundTaskManager.h"
#import "MAURConfig.h"
#import "MAURLocation.h"
#import "MAURActivity.h"
#import "MAURProviderDelegate.h"
#import "MAURLocationContract.h"
#import "MAURConfigurationContract.h"

FOUNDATION_EXPORT double BackgroundGeolocationPluginObjCVersionNumber;
FOUNDATION_EXPORT const unsigned char BackgroundGeolocationPluginObjCVersionString[];
