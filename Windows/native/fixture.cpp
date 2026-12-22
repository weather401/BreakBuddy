// Cross-export test fixture. Exercise the actual extension ABI with deterministic input.
#include "gdextension_interface.h"
namespace {
const char *frontmost_details() { return "Code.exe\nCode.exe"; }
const char *display_identifiers() { return "test"; }
double idle_seconds() { return 0; }
int64_t key_down_count() { return 0; }
int64_t mouse_down_count() { return 0; }
int64_t mouse_activity_count() { return 0; }
int64_t foreground_is_desktop() { return 0; }
int64_t read_desktop_state() { return 0; }
int64_t set_window_opacity(int64_t handle, int64_t percent) { return handle ? percent : 0; }
int64_t claim_desktop_instance() { return 1; }
int64_t login_item_status() { return -1; }
int64_t enable_login_item() { return -1; }
int64_t disable_login_item() { return -1; }
int64_t request_weather_location() { return -4; }
int64_t poll_weather_location() { return -4; }
int64_t cancel_weather_location() { return 0; }
int64_t counters_ready() { return 1; }
void cleanup() {}
#define BB_EXPORT
#include "bindings.inc"
