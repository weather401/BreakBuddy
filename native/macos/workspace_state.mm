#import <AppKit/AppKit.h>
#import <CoreGraphics/CoreGraphics.h>

#include "workspace_state.h"

#include <array>
#include <cmath>

namespace {
constexpr std::int64_t SESSION_UNAVAILABLE = 1;
constexpr std::int64_t FULLSCREEN = 2;
constexpr NSTimeInterval WINDOW_REFRESH_INTERVAL = 4.0;

NSMutableArray *observers;
bool screen_sleeping = false;
bool system_sleeping = false;
bool session_inactive = false;
bool refresh_needed = true;
bool fullscreen = false;
NSTimeInterval last_refresh = 0;

void watch(NSNotificationName name, void (^handler)(NSNotification *)) {
    id token = [NSWorkspace.sharedWorkspace.notificationCenter addObserverForName:name
        object:nil queue:NSOperationQueue.mainQueue usingBlock:handler];
    [observers addObject:token];
}

// A process launched after the sleep notification needs an initial snapshot.
// Sleeping displays can be online without being in the active display list.
bool all_displays_asleep() {
    std::array<CGDirectDisplayID, 32> displays{};
    uint32_t count = 0;
    if (CGGetOnlineDisplayList(displays.size(), displays.data(), &count) != kCGErrorSuccess ||
        count == 0 || count >= displays.size()) {
        return false; // Don't hide on an unavailable or possibly truncated list.
    }
    for (uint32_t i = 0; i < count; ++i) {
        if (!CGDisplayIsAsleep(displays[i])) {
            return false;
        }
    }
    return true;
}

void start_observing() {
    if (observers != nil) {
        return;
    }
    observers = [NSMutableArray array];
    watch(NSWorkspaceScreensDidSleepNotification, ^(NSNotification *) { screen_sleeping = true; });
    watch(NSWorkspaceScreensDidWakeNotification, ^(NSNotification *) {
        screen_sleeping = false;
        refresh_needed = true;
    });
    watch(NSWorkspaceWillSleepNotification, ^(NSNotification *) { system_sleeping = true; });
    watch(NSWorkspaceDidWakeNotification, ^(NSNotification *) {
        system_sleeping = false;
        refresh_needed = true;
    });
    watch(NSWorkspaceSessionDidResignActiveNotification, ^(NSNotification *) { session_inactive = true; });
    watch(NSWorkspaceSessionDidBecomeActiveNotification, ^(NSNotification *) {
        session_inactive = false;
        refresh_needed = true;
    });
    watch(NSWorkspaceActiveSpaceDidChangeNotification, ^(NSNotification *) { refresh_needed = true; });
    watch(NSWorkspaceDidActivateApplicationNotification, ^(NSNotification *) { refresh_needed = true; });
    screen_sleeping = all_displays_asleep();
    system_sleeping = false;
    session_inactive = false;
    refresh_needed = true;
}

bool covers_display(CGRect window, CGRect display) {
    constexpr CGFloat tolerance = 2;
    return std::fabs(CGRectGetMinX(window) - CGRectGetMinX(display)) <= tolerance &&
           std::fabs(CGRectGetMinY(window) - CGRectGetMinY(display)) <= tolerance &&
           std::fabs(CGRectGetMaxX(window) - CGRectGetMaxX(display)) <= tolerance &&
           std::fabs(CGRectGetMaxY(window) - CGRectGetMaxY(display)) <= tolerance;
}

void refresh_fullscreen() {
    fullscreen = false;
    NSRunningApplication *application = NSWorkspace.sharedWorkspace.frontmostApplication;
    if (application == nil) {
        return;
    }
    // Our own window (for example Settings opened over a full-screen app) is not a full-screen
    // foreground. Clear the flag so the pet is not left hidden behind it.
    if (application.processIdentifier == NSProcessInfo.processInfo.processIdentifier) {
        return;
    }
    if (application.activationPolicy != NSApplicationActivationPolicyRegular) {
        return;
    }
    std::array<CGDirectDisplayID, 32> displays{};
    uint32_t count = 0;
    if (CGGetActiveDisplayList(displays.size(), displays.data(), &count) != kCGErrorSuccess) {
        return;
    }
    constexpr CGWindowListOption options = kCGWindowListOptionOnScreenOnly | kCGWindowListExcludeDesktopElements;
    NSArray *windows = CFBridgingRelease(CGWindowListCopyWindowInfo(options, kCGNullWindowID));
    for (NSDictionary *window in windows) {
        NSNumber *owner = window[(__bridge NSString *)kCGWindowOwnerPID];
        NSNumber *layer = window[(__bridge NSString *)kCGWindowLayer];
        NSDictionary *bounds = window[(__bridge NSString *)kCGWindowBounds];
        CGRect rectangle;
        if (owner.intValue != application.processIdentifier || layer == nil || layer.intValue != 0 ||
            bounds == nil || !CGRectMakeWithDictionaryRepresentation((__bridge CFDictionaryRef)bounds, &rectangle)) {
            continue;
        }
        for (uint32_t index = 0; index < count; ++index) {
            if (covers_display(rectangle, CGDisplayBounds(displays[index]))) {
                fullscreen = true;
                return;
            }
        }
    }
}
} // namespace

std::int64_t read_desktop_state() {
    @autoreleasepool {
        if (NSApp == nil) {
            return 0;
        }
        if (observers == nil) {
            NSDictionary *session = CFBridgingRelease(CGSessionCopyCurrentDictionary());
            if (session == nil) {
                return 0;
            }
            start_observing();
        }
        const bool asleep = screen_sleeping || system_sleeping || session_inactive;
        const NSTimeInterval now = NSProcessInfo.processInfo.systemUptime;
        if (!asleep && (refresh_needed || now - last_refresh >= WINDOW_REFRESH_INTERVAL)) {
            refresh_fullscreen();
            last_refresh = now;
            refresh_needed = false;
        }
        return (asleep ? SESSION_UNAVAILABLE : 0) | (fullscreen ? FULLSCREEN : 0);
    }
}

void stop_desktop_observation() {
    if (observers == nil) {
        return;
    }
    NSNotificationCenter *center = NSWorkspace.sharedWorkspace.notificationCenter;
    for (id token in observers) {
        [center removeObserver:token];
    }
    observers = nil;
}
