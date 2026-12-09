#import <AppKit/AppKit.h>
#import <ServiceManagement/ServiceManagement.h>

#include "login_item.h"

namespace {
constexpr std::int64_t UNAVAILABLE = -1;
constexpr std::int64_t CHANGE_FAILED = -2;

bool is_idle_room_bundle() {
    return [NSBundle.mainBundle.bundleIdentifier isEqualToString:@"local.idleroom.desktop"];
}
} // namespace

std::int64_t login_item_status() {
    @autoreleasepool {
        return is_idle_room_bundle() ? static_cast<std::int64_t>(SMAppService.mainAppService.status) : UNAVAILABLE;
    }
}

std::int64_t enable_login_item() {
    @autoreleasepool {
        if (!is_idle_room_bundle()) {
            return UNAVAILABLE;
        }
        SMAppService *service = SMAppService.mainAppService;
        if (service.status == SMAppServiceStatusEnabled || service.status == SMAppServiceStatusRequiresApproval) {
            return service.status;
        }
        NSError *error = nil;
        if (![service registerAndReturnError:&error] && service.status != SMAppServiceStatusRequiresApproval) {
            return CHANGE_FAILED;
        }
        return service.status;
    }
}

std::int64_t disable_login_item() {
    @autoreleasepool {
        if (!is_idle_room_bundle()) {
            return UNAVAILABLE;
        }
        SMAppService *service = SMAppService.mainAppService;
        if (service.status == SMAppServiceStatusNotRegistered) {
            return service.status;
        }
        NSError *error = nil;
        return [service unregisterAndReturnError:&error] ? static_cast<std::int64_t>(service.status) : CHANGE_FAILED;
    }
}


std::int64_t open_login_items() {
    [SMAppService openSystemSettingsLoginItems];
    return 0;
}
