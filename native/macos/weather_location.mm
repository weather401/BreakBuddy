#import <AppKit/AppKit.h>
#import <CoreLocation/CoreLocation.h>
#import <Foundation/Foundation.h>

#include "weather_location.h"
#include <cmath>

namespace {
constexpr std::int64_t pending = -1;
constexpr std::int64_t denied = -2;
constexpr std::int64_t unavailable = -3;
constexpr std::int64_t empty = -4;
constexpr std::int64_t waiting_permission = -5;
std::int64_t result = empty;
}

@interface IdleRoomWeatherLocation : NSObject <CLLocationManagerDelegate>
@property(nonatomic, strong) CLLocationManager *manager;
@property(nonatomic) BOOL requestedFix;
@property(nonatomic) BOOL requestedPermission;
- (void)begin;
- (void)finish:(std::int64_t)value;
@end

@implementation IdleRoomWeatherLocation

- (void)begin {
    self.requestedFix = NO;
    self.requestedPermission = NO;
    self.manager = [[CLLocationManager alloc] init];
    self.manager.desiredAccuracy = kCLLocationAccuracyThreeKilometers;
    self.manager.delegate = self;
}

- (void)locationManagerDidChangeAuthorization:(CLLocationManager *)manager {
    if (manager != self.manager) {
        return;
    }
    switch (manager.authorizationStatus) {
        case kCLAuthorizationStatusNotDetermined:
            result = waiting_permission;
            if (!self.requestedPermission) {
                self.requestedPermission = YES;
                // LSUIElement apps may be inactive. Ask after activation, and wait
                // for the authorization callback before requesting a fix.
                [NSApp activateIgnoringOtherApps:YES];
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (manager == self.manager && manager.authorizationStatus == kCLAuthorizationStatusNotDetermined) {
                        [manager requestWhenInUseAuthorization];
                    }
                });
            }
            break;
        case kCLAuthorizationStatusAuthorizedAlways:
            result = pending;
            if (!self.requestedFix) {
                self.requestedFix = YES;
                [manager requestLocation];
            }
            break;
        case kCLAuthorizationStatusDenied:
        case kCLAuthorizationStatusRestricted:
            [self finish:denied];
            break;
    }
}

- (void)locationManager:(CLLocationManager *)manager didUpdateLocations:(NSArray<CLLocation *> *)locations {
    if (manager != self.manager) {
        return;
    }
    CLLocation *location = locations.lastObject;
    CLLocationCoordinate2D point = location.coordinate;
    if (location == nil || location.horizontalAccuracy < 0 || !CLLocationCoordinate2DIsValid(point)) {
        [self finish:unavailable];
        return;
    }
    // Only transfer a roughly city-level grid cell to Godot. No raw fix is serialized.
    auto latitude = static_cast<std::int64_t>(std::llround(point.latitude * 10)) + 900;
    auto longitude = static_cast<std::int64_t>(std::llround(point.longitude * 10)) + 1800;
    [self finish:latitude * 3601 + longitude];
}

- (void)locationManager:(CLLocationManager *)manager didFailWithError:(NSError *)error {
    if (manager != self.manager) {
        return;
    }
    auto status = manager.authorizationStatus;
    if (status == kCLAuthorizationStatusNotDetermined) {
        result = waiting_permission;
        return;
    }
    if (status == kCLAuthorizationStatusDenied || status == kCLAuthorizationStatusRestricted) {
        [self finish:denied];
    } else {
        // A failed fix can also occur after access is granted. Only the system
        // authorization status determines whether we show a permission warning.
        [self finish:unavailable];
    }
}

- (void)finish:(std::int64_t)value {
    self.manager.delegate = nil;
    [self.manager stopUpdatingLocation];
    self.manager = nil;
    result = value;
}
@end

static IdleRoomWeatherLocation *location_request;

std::int64_t request_weather_location() {
    if (!NSThread.isMainThread || ![NSBundle.mainBundle objectForInfoDictionaryKey:@"NSLocationUsageDescription"] ||
            ![NSBundle.mainBundle objectForInfoDictionaryKey:@"NSLocationWhenInUseUsageDescription"]) {
        return unavailable;
    }
    if (result == pending || result == waiting_permission) {
        return result;
    }
    if (!location_request) {
        location_request = [[IdleRoomWeatherLocation alloc] init];
    }
    result = pending;
    [location_request begin];
    return result;
}

std::int64_t poll_weather_location() {
    auto value = result;
    if (value != pending && value != waiting_permission) {
        result = empty;
    }
    return value;
}

std::int64_t cancel_weather_location() {
    [location_request finish:empty];
    location_request = nil;
    result = empty;
    return result;
}
