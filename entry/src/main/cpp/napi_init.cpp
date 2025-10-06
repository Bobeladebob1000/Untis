// napi.cpp (Native C++ Code)

#include "napi/native_api.h"
// HINWEIS: 'napi/native_node_api.h' wurde entfernt.

// Manuelle Definition des NAPI_CALL Makros 
#define NAPI_CALL(env, call) \
    do { \
        napi_status status = (call); \
        if (status != napi_ok) { \
            const napi_extended_error_info *error_info = NULL; \
            napi_get_last_error_info(env, &error_info); \
            const char* err_message = error_info->error_message != NULL ? error_info->error_message : "empty error message"; \
            napi_throw_error(env, NULL, err_message); \
            return NULL; \
        } \
    } while (0)

#include <string>
#include <sstream>

napi_value getUntisTimetable(napi_env env, napi_callback_info info) {
    size_t argc = 1;
    napi_value args[1];
    NAPI_CALL(env, napi_get_cb_info(env, info, &argc, args, nullptr, nullptr));

    std::string dateStr = "2025-09-29"; 
    if (argc >= 1) {
        size_t bufsize = 0;
        NAPI_CALL(env, napi_get_value_string_utf8(env, args[0], nullptr, 0, &bufsize));
        dateStr.resize(bufsize);
        NAPI_CALL(env, napi_get_value_string_utf8(env, args[0], dateStr.data(), bufsize + 1, &bufsize));
    }

    std::stringstream ss;
    ss << "{\"status\":\"DUMMY_DATA\",\"requested_date\":\"" << dateStr << "\",\"message\":\"C++-Logik OK!\"}";
    std::string result = ss.str();

    napi_value napiResult;
    NAPI_CALL(env, napi_create_string_utf8(env, result.c_str(), result.length(), &napiResult));

    return napiResult;
}

static napi_value Init(napi_env env, napi_value exports) {
    napi_property_descriptor desc[] = {
        {"getUntisTimetable", nullptr, getUntisTimetable, nullptr, nullptr, nullptr, napi_default, nullptr}
    };
    NAPI_CALL(env, napi_define_properties(env, exports, sizeof(desc) / sizeof(desc[0]), desc));
    return exports;
}

extern "C" __attribute__((constructor))
void RegisterModule(void) {
    napi_module module = {
        .nm_version = 1,
        .nm_flags = 0,
        .nm_filename = nullptr,
        .nm_register_func = Init,
        .nm_modname = "libentry",
        .nm_priv = nullptr,
        .reserved = {0}
    };
    napi_module_register(&module);
}