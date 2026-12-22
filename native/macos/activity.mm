#import <AppKit/AppKit.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

#include "gdextension_interface.h"
#include "workspace_state.h"
#include "login_item.h"
#include "weather_location.h"
#include "desktop_instance.h"

#include <cstddef>
#include <cstdint>
#include <type_traits>

@protocol DeskDaysUpdater
- (instancetype)initWithStartingUpdater:(BOOL)start updaterDelegate:(id)updaterDelegate
                     userDriverDelegate:(id)userDriverDelegate;
- (void)checkForUpdates:(id)sender;
@end

// LSUIElement applications receive a reopen Apple event even without a Dock window.
// Defer scene changes to the Godot main loop, outside AppKit's event dispatch.
@interface IdleRoomReopen : NSObject
@property(nonatomic) BOOL pending;
@end

@implementation IdleRoomReopen
- (void)reopen:(NSAppleEventDescriptor *)event reply:(NSAppleEventDescriptor *)reply {
    (void)event;
    (void)reply;
    self.pending = YES;
}
@end

namespace {
IdleRoomReopen *reopen_handler;

std::int64_t observe_reopen() {
    if (!NSThread.isMainThread || !NSApp) {
        return 0;
    }
    if (!reopen_handler) {
        reopen_handler = [IdleRoomReopen new];
        [NSAppleEventManager.sharedAppleEventManager setEventHandler:reopen_handler
            andSelector:@selector(reopen:reply:) forEventClass:kCoreEventClass andEventID:kAEReopenApplication];
    }
    return 1;
}

std::int64_t take_reopen() {
    const BOOL pending = reopen_handler.pending;
    reopen_handler.pending = NO;
    return pending;
}

constexpr char CLASS_NAME[] = "IdleRoomMacActivity";
// The build script checks these opaque value sizes against the installed Godot API.
struct alignas(void *) GodotName { std::byte storage[8]; };
struct alignas(void *) GodotString { std::byte storage[8]; };

GDExtensionInterfaceStringNameNewWithUtf8Chars make_name;
GDExtensionInterfaceStringNewWithUtf8Chars make_string;
GDExtensionInterfaceVariantGetPtrDestructor get_destructor;
GDExtensionInterfaceGetVariantFromTypeConstructor variant_from;
GDExtensionInterfaceGetVariantToTypeConstructor variant_to;
GDExtensionInterfaceVariantDestroy destroy_variant;
GDExtensionInterfaceClassdbRegisterExtensionClass6 register_class;
GDExtensionInterfaceClassdbRegisterExtensionClassMethod register_method;
GDExtensionInterfaceClassdbUnregisterExtensionClass unregister_class;
GDExtensionClassLibraryPtr library;

NSRunningApplication *foreground_application() {
    NSRunningApplication *application = NSWorkspace.sharedWorkspace.frontmostApplication;
    if (application == nil || application.processIdentifier == NSProcessInfo.processInfo.processIdentifier) {
        return nil;
    }
    return application;
}

NSString *frontmost_identifier() {
    return foreground_application().bundleIdentifier ?: @"";
}

bool finder_has_window(NSRunningApplication *application) {
    constexpr CGWindowListOption options = kCGWindowListOptionOnScreenOnly | kCGWindowListExcludeDesktopElements;
    NSArray *windows = CFBridgingRelease(CGWindowListCopyWindowInfo(options, kCGNullWindowID));
    for (NSDictionary *window in windows) {
        NSNumber *owner = window[(__bridge NSString *)kCGWindowOwnerPID];
        NSNumber *layer = window[(__bridge NSString *)kCGWindowLayer];
        if (owner.intValue == application.processIdentifier && layer != nil && layer.intValue == 0) {
            return true;
        }
    }
    return false;
}

std::int64_t foreground_is_desktop() {
    @autoreleasepool {
        NSRunningApplication *application = NSWorkspace.sharedWorkspace.frontmostApplication;
        return application == nil ||
            ([application.bundleIdentifier isEqualToString:@"com.apple.finder"] && !finder_has_window(application));
    }
}

NSString *frontmost_details() {
    NSRunningApplication *application = foreground_application();
    NSString *identifier = application.bundleIdentifier;
    if (identifier.length == 0) {
        return @"";
    }
    return [NSString stringWithFormat:@"%@\n%@", identifier, application.localizedName ?: @""];
}

NSString *display_identifiers() {
    NSMutableArray<NSString *> *identifiers = [NSMutableArray array];
    for (NSScreen *screen in NSScreen.screens) {
        NSNumber *number = screen.deviceDescription[@"NSScreenNumber"];
        CFUUIDRef uuid = number ? CGDisplayCreateUUIDFromDisplayID(number.unsignedIntValue) : nullptr;
        NSString *identifier = @"";
        if (uuid) {
            identifier = CFBridgingRelease(CFUUIDCreateString(kCFAllocatorDefault, uuid));
            CFRelease(uuid);
        }
        [identifiers addObject:identifier];
    }
    return [identifiers componentsJoinedByString:@"\n"];
}

double idle_seconds() {
    return CGEventSourceSecondsSinceLastEventType(
        kCGEventSourceStateCombinedSessionState, kCGAnyInputEventType);
}

std::int64_t key_down_count() {
    // The session counter exposes no key codes or typed text.
    return CGEventSourceCounterForEventType(kCGEventSourceStateCombinedSessionState, kCGEventKeyDown);
}

std::int64_t mouse_down_count() {
    constexpr CGEventType clicks[] = {
        kCGEventLeftMouseDown, kCGEventRightMouseDown, kCGEventOtherMouseDown,
    };
    std::int64_t count = 0;
    for (CGEventType type : clicks) {
        count += CGEventSourceCounterForEventType(kCGEventSourceStateCombinedSessionState, type);
    }
    return count;
}

std::int64_t mouse_activity_count() {
    constexpr CGEventType mouse_events[] = {
        kCGEventMouseMoved, kCGEventLeftMouseDragged, kCGEventRightMouseDragged,
        kCGEventOtherMouseDragged, kCGEventLeftMouseDown, kCGEventRightMouseDown,
        kCGEventOtherMouseDown, kCGEventScrollWheel,
    };
    std::int64_t count = 0;
    for (CGEventType type : mouse_events) {
        count += CGEventSourceCounterForEventType(kCGEventSourceStateCombinedSessionState, type);
    }
    return count;
}

template <NSString *(*Read)()>
void call_string(void *, GDExtensionClassInstancePtr, const GDExtensionConstVariantPtr *,
                    GDExtensionInt, GDExtensionVariantPtr result, GDExtensionCallError *error) {
    @autoreleasepool {
        GodotString value;
        make_string(&value, Read().UTF8String);
        destroy_variant(result);
        variant_from(GDEXTENSION_VARIANT_TYPE_STRING)(result, &value);
        get_destructor(GDEXTENSION_VARIANT_TYPE_STRING)(&value);
        error->error = GDEXTENSION_CALL_OK;
    }
}

void call_idle(void *, GDExtensionClassInstancePtr, const GDExtensionConstVariantPtr *,
               GDExtensionInt, GDExtensionVariantPtr result, GDExtensionCallError *error) {
    double seconds = idle_seconds();
    destroy_variant(result);
    variant_from(GDEXTENSION_VARIANT_TYPE_FLOAT)(result, &seconds);
    error->error = GDEXTENSION_CALL_OK;
}

template <NSString *(*Read)()>
void read_string(void *, GDExtensionClassInstancePtr, const GDExtensionConstTypePtr *,
                    GDExtensionTypePtr result) {
    @autoreleasepool {
        get_destructor(GDEXTENSION_VARIANT_TYPE_STRING)(result);
        make_string(result, Read().UTF8String);
    }
}

void read_idle(void *, GDExtensionClassInstancePtr, const GDExtensionConstTypePtr *,
               GDExtensionTypePtr result) {
    *static_cast<double *>(result) = idle_seconds();
}

template <std::int64_t (*Read)()>
void call_int(void *, GDExtensionClassInstancePtr, const GDExtensionConstVariantPtr *,
              GDExtensionInt, GDExtensionVariantPtr result, GDExtensionCallError *error) {
    std::int64_t state = Read();
    destroy_variant(result);
    variant_from(GDEXTENSION_VARIANT_TYPE_INT)(result, &state);
    error->error = GDEXTENSION_CALL_OK;
}

template <std::int64_t (*Read)()>
void ptrcall_int(void *, GDExtensionClassInstancePtr, const GDExtensionConstTypePtr *, GDExtensionTypePtr result) {
    *static_cast<std::int64_t *>(result) = Read();
}

NSWindow *window_from_handle(std::int64_t handle) {
    if (!NSThread.isMainThread || handle == 0) {
        return nil;
    }
    for (NSWindow *window in NSApp.windows) {
        if (reinterpret_cast<std::uintptr_t>((__bridge void *)window) == static_cast<std::uintptr_t>(handle)) {
            return window;
        }
    }
    return nil;
}

// Unknown handles must never strand the overlay in the suspended state.
std::int64_t window_occluded(std::int64_t handle) {
    NSWindow *window = window_from_handle(handle);
    return window && !(window.occlusionState & NSWindowOcclusionStateVisible) ? 1 : 0;
}

std::int64_t remove_window_shadow(std::int64_t handle) {
    NSWindow *window = window_from_handle(handle);
    if (window == nil) {
        return 0;
    }
    window.hasShadow = NO;
    return 1;
}

// Apply opacity once to the composited room, so overlapping sprites stay opaque to each other.
std::int64_t set_window_opacity(std::int64_t handle, std::int64_t percent) {
    NSWindow *window = window_from_handle(handle);
    if (!window || percent < 50 || percent > 100) {
        return 0;
    }
    window.alphaValue = percent / 100.0;
    return static_cast<std::int64_t>(window.alphaValue * 100.0 + 0.5);
}

NSOpenPanel *application_panel;
NSString *application_selection;

std::int64_t choose_application(std::int64_t handle) {
    NSWindow *window = window_from_handle(handle);
    if (window == nil || window.attachedSheet != nil || application_panel != nil) {
        return 0;
    }
    application_selection = nil;
    application_panel = NSOpenPanel.openPanel;
    application_panel.canChooseFiles = YES;
    application_panel.canChooseDirectories = NO;
    application_panel.allowsMultipleSelection = NO;
    application_panel.treatsFilePackagesAsDirectories = NO;
    application_panel.allowedContentTypes = @[UTTypeApplicationBundle];
    application_panel.directoryURL = [NSURL fileURLWithPath:@"/Applications" isDirectory:YES];
    [application_panel beginSheetModalForWindow:window completionHandler:^(NSModalResponse response) {
        // An empty result means the sheet is still open; cancellation is not a file path.
        application_selection = response == NSModalResponseOK ? (application_panel.URL.path ?: @".") : @".";
        application_panel = nil;
    }];
    return 1;
}

NSString *take_application_selection() {
    NSString *selection = application_selection ?: @"";
    application_selection = nil;
    return selection;
}

std::int64_t update_support_available() {
    NSBundle *app = NSBundle.mainBundle;
    if ([app objectForInfoDictionaryKey:@"SUFeedURL"] == nil ||
        [app objectForInfoDictionaryKey:@"SUPublicEDKey"] == nil) {
        return 0;
    }
    NSURL *framework = [app.privateFrameworksURL URLByAppendingPathComponent:@"Sparkle.framework"];
    return framework != nil && [NSFileManager.defaultManager fileExistsAtPath:framework.path] ? 1 : 0;
}

std::int64_t check_for_updates() {
    if (!NSThread.isMainThread || !update_support_available()) {
        return 0;
    }
    static id<DeskDaysUpdater> updater;
    if (updater == nil) {
        NSURL *frameworkURL = [NSBundle.mainBundle.privateFrameworksURL URLByAppendingPathComponent:@"Sparkle.framework"];
        NSBundle *framework = [NSBundle bundleWithURL:frameworkURL];
        if (framework == nil || ![framework loadAndReturnError:nullptr]) {
            return 0;
        }
        Class controller = [framework classNamed:@"SPUStandardUpdaterController"];
        updater = [(id<DeskDaysUpdater>)[controller alloc] initWithStartingUpdater:YES
            updaterDelegate:nil userDriverDelegate:nil];
        if (updater == nil) {
            return 0;
        }
    }
    [updater checkForUpdates:nil];
    return 1;
}

template <auto Run>
void call_with_int(void *, GDExtensionClassInstancePtr, const GDExtensionConstVariantPtr *args,
                   GDExtensionInt count, GDExtensionVariantPtr result, GDExtensionCallError *error) {
    constexpr int arity = std::is_invocable_v<decltype(Run), std::int64_t> ? 1 : 2;
    if (count != arity) {
        error->error = count < arity ? GDEXTENSION_CALL_ERROR_TOO_FEW_ARGUMENTS : GDEXTENSION_CALL_ERROR_TOO_MANY_ARGUMENTS;
        error->expected = arity;
        return;
    }
    std::int64_t values[arity]{};
    for (int i = 0; i < arity; ++i) {
        variant_to(GDEXTENSION_VARIANT_TYPE_INT)(&values[i], const_cast<GDExtensionVariantPtr>(args[i]));
    }
    std::int64_t applied;
    if constexpr (arity == 1) {
        applied = Run(values[0]);
    } else {
        applied = Run(values[0], values[1]);
    }
    destroy_variant(result);
    variant_from(GDEXTENSION_VARIANT_TYPE_INT)(result, &applied);
    error->error = GDEXTENSION_CALL_OK;
}

template <auto Run>
void ptrcall_with_int(void *, GDExtensionClassInstancePtr, const GDExtensionConstTypePtr *args,
                     GDExtensionTypePtr result) {
    auto handle = *static_cast<const std::int64_t *>(args[0]);
    if constexpr (std::is_invocable_v<decltype(Run), std::int64_t>) {
        *static_cast<std::int64_t *>(result) = Run(handle);
    } else {
        *static_cast<std::int64_t *>(result) = Run(handle, *static_cast<const std::int64_t *>(args[1]));
    }
}

void add_method(GodotName &class_name, const char *method_name, GDExtensionVariantType type,
                GDExtensionClassMethodCall callback, GDExtensionClassMethodPtrCall ptr_callback,
                const char *integer_argument = nullptr, const char *second_argument = nullptr) {
    GodotName name, empty_name;
    GodotString hint;
    make_name(&name, method_name);
    make_name(&empty_name, "");
    make_string(&hint, "");
    GDExtensionPropertyInfo result{};
    result.type = type;
    result.name = &empty_name;
    result.class_name = &empty_name;
    result.hint_string = &hint;
    result.usage = 6; // PROPERTY_USAGE_DEFAULT

    GDExtensionClassMethodInfo method{};
    method.name = &name;
    method.call_func = callback;
    method.ptrcall_func = ptr_callback;
    method.method_flags = GDEXTENSION_METHOD_FLAG_NORMAL | GDEXTENSION_METHOD_FLAG_STATIC;
    method.has_return_value = true;
    method.return_value_info = &result;
    GodotName names[2];
    GDExtensionPropertyInfo arguments[2] = {result, result};
    GDExtensionClassMethodArgumentMetadata metadata[2];
    method.argument_count = second_argument ? 2 : (integer_argument ? 1 : 0);
    for (unsigned i = 0; i < method.argument_count; ++i) {
        make_name(&names[i], i == 0 ? integer_argument : second_argument);
        arguments[i].type = GDEXTENSION_VARIANT_TYPE_INT;
        arguments[i].name = &names[i];
        metadata[i] = GDEXTENSION_METHOD_ARGUMENT_METADATA_INT_IS_INT64;
    }
    if (method.argument_count) {
        method.arguments_info = arguments;
        method.arguments_metadata = metadata;
    }
    register_method(library, &class_name, &method);
    for (unsigned i = 0; i < method.argument_count; ++i) {
        get_destructor(GDEXTENSION_VARIANT_TYPE_STRING_NAME)(&names[i]);
    }
    get_destructor(GDEXTENSION_VARIANT_TYPE_STRING)(&hint);
    get_destructor(GDEXTENSION_VARIANT_TYPE_STRING_NAME)(&empty_name);
    get_destructor(GDEXTENSION_VARIANT_TYPE_STRING_NAME)(&name);
}

void initialize(void *, GDExtensionInitializationLevel level) {
    if (level != GDEXTENSION_INITIALIZATION_SCENE) {
        return;
    }
    GodotName class_name, parent_name;
    make_name(&class_name, CLASS_NAME);
    make_name(&parent_name, "Object");
    GDExtensionClassCreationInfo6 info{};
    info.is_abstract = true;
    info.is_exposed = true;
    info.free_instance_func = [](void *, GDExtensionClassInstancePtr) {};
    register_class(library, &class_name, &parent_name, &info);
    add_method(class_name, "frontmost_bundle_id", GDEXTENSION_VARIANT_TYPE_STRING,
               call_string<frontmost_identifier>, read_string<frontmost_identifier>);
    add_method(class_name, "frontmost_app_details", GDEXTENSION_VARIANT_TYPE_STRING,
               call_string<frontmost_details>, read_string<frontmost_details>);
    add_method(class_name, "display_identifiers", GDEXTENSION_VARIANT_TYPE_STRING,
               call_string<display_identifiers>, read_string<display_identifiers>);
    add_method(class_name, "idle_seconds", GDEXTENSION_VARIANT_TYPE_FLOAT, call_idle, read_idle);
    add_method(class_name, "key_down_count", GDEXTENSION_VARIANT_TYPE_INT,
               call_int<key_down_count>, ptrcall_int<key_down_count>);
    add_method(class_name, "mouse_down_count", GDEXTENSION_VARIANT_TYPE_INT,
               call_int<mouse_down_count>, ptrcall_int<mouse_down_count>);
    add_method(class_name, "mouse_activity_count", GDEXTENSION_VARIANT_TYPE_INT,
               call_int<mouse_activity_count>, ptrcall_int<mouse_activity_count>);
    add_method(class_name, "foreground_is_desktop", GDEXTENSION_VARIANT_TYPE_INT,
               call_int<foreground_is_desktop>, ptrcall_int<foreground_is_desktop>);
    add_method(class_name, "desktop_state", GDEXTENSION_VARIANT_TYPE_INT,
               call_int<read_desktop_state>, ptrcall_int<read_desktop_state>);
    add_method(class_name, "set_window_opacity", GDEXTENSION_VARIANT_TYPE_INT,
               call_with_int<set_window_opacity>, ptrcall_with_int<set_window_opacity>, "handle", "percent");
    add_method(class_name, "window_occluded", GDEXTENSION_VARIANT_TYPE_INT,
               call_with_int<window_occluded>, ptrcall_with_int<window_occluded>, "handle");
    add_method(class_name, "remove_window_shadow", GDEXTENSION_VARIANT_TYPE_INT,
               call_with_int<remove_window_shadow>, ptrcall_with_int<remove_window_shadow>, "handle");
    add_method(class_name, "choose_application", GDEXTENSION_VARIANT_TYPE_INT,
               call_with_int<choose_application>, ptrcall_with_int<choose_application>, "handle");
    add_method(class_name, "take_application_selection", GDEXTENSION_VARIANT_TYPE_STRING,
               call_string<take_application_selection>, read_string<take_application_selection>);
    add_method(class_name, "update_support_available", GDEXTENSION_VARIANT_TYPE_INT,
               call_int<update_support_available>, ptrcall_int<update_support_available>);
    add_method(class_name, "check_for_updates", GDEXTENSION_VARIANT_TYPE_INT,
               call_int<check_for_updates>, ptrcall_int<check_for_updates>);
    add_method(class_name, "observe_reopen", GDEXTENSION_VARIANT_TYPE_INT,
               call_int<observe_reopen>, ptrcall_int<observe_reopen>);
    add_method(class_name, "take_reopen", GDEXTENSION_VARIANT_TYPE_INT,
               call_int<take_reopen>, ptrcall_int<take_reopen>);
    add_method(class_name, "claim_desktop_instance", GDEXTENSION_VARIANT_TYPE_INT,
               call_int<claim_desktop_instance>, ptrcall_int<claim_desktop_instance>);
    add_method(class_name, "open_login_items", GDEXTENSION_VARIANT_TYPE_INT,
               call_int<open_login_items>, ptrcall_int<open_login_items>);
    add_method(class_name, "login_item_status", GDEXTENSION_VARIANT_TYPE_INT,
               call_int<login_item_status>, ptrcall_int<login_item_status>);
    add_method(class_name, "enable_login_item", GDEXTENSION_VARIANT_TYPE_INT,
               call_int<enable_login_item>, ptrcall_int<enable_login_item>);
    add_method(class_name, "disable_login_item", GDEXTENSION_VARIANT_TYPE_INT,
               call_int<disable_login_item>, ptrcall_int<disable_login_item>);
    add_method(class_name, "request_weather_location", GDEXTENSION_VARIANT_TYPE_INT,
               call_int<request_weather_location>, ptrcall_int<request_weather_location>);
    add_method(class_name, "poll_weather_location", GDEXTENSION_VARIANT_TYPE_INT,
               call_int<poll_weather_location>, ptrcall_int<poll_weather_location>);
    add_method(class_name, "cancel_weather_location", GDEXTENSION_VARIANT_TYPE_INT,
               call_int<cancel_weather_location>, ptrcall_int<cancel_weather_location>);
    get_destructor(GDEXTENSION_VARIANT_TYPE_STRING_NAME)(&parent_name);
    get_destructor(GDEXTENSION_VARIANT_TYPE_STRING_NAME)(&class_name);
}

void deinitialize(void *, GDExtensionInitializationLevel level) {
    if (level != GDEXTENSION_INITIALIZATION_SCENE) {
        return;
    }
    GodotName class_name;
    make_name(&class_name, CLASS_NAME);
    stop_desktop_observation();
    cancel_weather_location();
    if (reopen_handler) {
        [NSAppleEventManager.sharedAppleEventManager removeEventHandlerForEventClass:kCoreEventClass
            andEventID:kAEReopenApplication];
        reopen_handler = nil;
    }
    release_desktop_instance();
    unregister_class(library, &class_name);
    get_destructor(GDEXTENSION_VARIANT_TYPE_STRING_NAME)(&class_name);
}
} // namespace

extern "C" GDExtensionBool idle_room_activity_init(GDExtensionInterfaceGetProcAddress api,
                                                    GDExtensionClassLibraryPtr extension,
                                                    GDExtensionInitialization *out) {
    library = extension;
    make_name = reinterpret_cast<decltype(make_name)>(api("string_name_new_with_utf8_chars"));
    make_string = reinterpret_cast<decltype(make_string)>(api("string_new_with_utf8_chars"));
    get_destructor = reinterpret_cast<decltype(get_destructor)>(api("variant_get_ptr_destructor"));
    variant_from = reinterpret_cast<decltype(variant_from)>(api("get_variant_from_type_constructor"));
    variant_to = reinterpret_cast<decltype(variant_to)>(api("get_variant_to_type_constructor"));
    destroy_variant = reinterpret_cast<decltype(destroy_variant)>(api("variant_destroy"));
    register_class = reinterpret_cast<decltype(register_class)>(api("classdb_register_extension_class6"));
    register_method = reinterpret_cast<decltype(register_method)>(api("classdb_register_extension_class_method"));
    unregister_class = reinterpret_cast<decltype(unregister_class)>(api("classdb_unregister_extension_class"));
    if (!make_name || !make_string || !get_destructor || !variant_from || !variant_to || !destroy_variant ||
        !register_class || !register_method || !unregister_class) {
        return false;
    }
    out->minimum_initialization_level = GDEXTENSION_INITIALIZATION_SCENE;
    out->initialize = initialize;
    out->deinitialize = deinitialize;
    out->userdata = nullptr;
    return true;
}
