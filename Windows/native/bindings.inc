constexpr char CLASS_NAME[] = "IdleRoomWindowsActivity";
// Godot 4.7 float_64 ABI uses pointer-sized String and StringName values.
struct alignas(void *) GodotName { unsigned char storage[8]; };
struct alignas(void *) GodotString { unsigned char storage[8]; };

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

template <const char *(*Read)()>
void call_string(void *, GDExtensionClassInstancePtr, const GDExtensionConstVariantPtr *,
                    GDExtensionInt, GDExtensionVariantPtr result, GDExtensionCallError *error) {
    {
        GodotString value;
        make_string(&value, Read());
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

template <const char *(*Read)()>
void read_string(void *, GDExtensionClassInstancePtr, const GDExtensionConstTypePtr *,
                    GDExtensionTypePtr result) {
    {
        get_destructor(GDEXTENSION_VARIANT_TYPE_STRING)(result);
        make_string(result, Read());
    }
}

void read_idle(void *, GDExtensionClassInstancePtr, const GDExtensionConstTypePtr *,
               GDExtensionTypePtr result) {
    *static_cast<double *>(result) = idle_seconds();
}

template <int64_t (*Read)()>
void call_int(void *, GDExtensionClassInstancePtr, const GDExtensionConstVariantPtr *,
              GDExtensionInt, GDExtensionVariantPtr result, GDExtensionCallError *error) {
    int64_t state = Read();
    destroy_variant(result);
    variant_from(GDEXTENSION_VARIANT_TYPE_INT)(result, &state);
    error->error = GDEXTENSION_CALL_OK;
}

template <int64_t (*Read)()>
void ptrcall_int(void *, GDExtensionClassInstancePtr, const GDExtensionConstTypePtr *, GDExtensionTypePtr result) {
    *static_cast<int64_t *>(result) = Read();
}

template <auto Run>
void call_with_int(void *, GDExtensionClassInstancePtr, const GDExtensionConstVariantPtr *args,
                   GDExtensionInt count, GDExtensionVariantPtr result, GDExtensionCallError *error) {
    constexpr int arity = 2;
    if (count != arity) {
        error->error = count < arity ? GDEXTENSION_CALL_ERROR_TOO_FEW_ARGUMENTS : GDEXTENSION_CALL_ERROR_TOO_MANY_ARGUMENTS;
        error->expected = arity;
        return;
    }
    int64_t values[arity]{};
    for (int i = 0; i < arity; ++i) {
        variant_to(GDEXTENSION_VARIANT_TYPE_INT)(&values[i], const_cast<GDExtensionVariantPtr>(args[i]));
    }
    int64_t applied = Run(values[0], values[1]);
    destroy_variant(result);
    variant_from(GDEXTENSION_VARIANT_TYPE_INT)(result, &applied);
    error->error = GDEXTENSION_CALL_OK;
}

template <auto Run>
void ptrcall_with_int(void *, GDExtensionClassInstancePtr, const GDExtensionConstTypePtr *args,
                     GDExtensionTypePtr result) {
    auto handle = *static_cast<const int64_t *>(args[0]);
    *static_cast<int64_t *>(result) = Run(handle, *static_cast<const int64_t *>(args[1]));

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
    add_method(class_name, "frontmost_app_details", GDEXTENSION_VARIANT_TYPE_STRING,
               call_string<frontmost_details>, read_string<frontmost_details>);
    add_method(class_name, "display_identifiers", GDEXTENSION_VARIANT_TYPE_STRING,
               call_string<display_identifiers>, read_string<display_identifiers>);
    add_method(class_name, "idle_seconds", GDEXTENSION_VARIANT_TYPE_FLOAT, call_idle, read_idle);
#ifdef _WIN32
    add_method(class_name, "context_window", GDEXTENSION_VARIANT_TYPE_INT,
               call_with_int<context_window>, ptrcall_with_int<context_window>, "handle", "operation");
    add_method(class_name, "take_context_event", GDEXTENSION_VARIANT_TYPE_INT,
               call_int<take_context_event>, ptrcall_int<take_context_event>);
    add_method(class_name, "pointer_buttons", GDEXTENSION_VARIANT_TYPE_INT,
               call_int<pointer_buttons>, ptrcall_int<pointer_buttons>);
#endif
    add_method(class_name, "counters_ready", GDEXTENSION_VARIANT_TYPE_INT,
               call_int<counters_ready>, ptrcall_int<counters_ready>);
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
    add_method(class_name, "claim_desktop_instance", GDEXTENSION_VARIANT_TYPE_INT,
               call_int<claim_desktop_instance>, ptrcall_int<claim_desktop_instance>);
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
    cleanup();
    unregister_class(library, &class_name);
    get_destructor(GDEXTENSION_VARIANT_TYPE_STRING_NAME)(&class_name);
}
} // namespace

extern "C" BB_EXPORT GDExtensionBool idle_room_activity_init(GDExtensionInterfaceGetProcAddress api,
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
