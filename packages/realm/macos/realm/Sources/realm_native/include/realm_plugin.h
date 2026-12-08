#ifndef FLUTTER_PLUGIN_REALM_PLUGIN_H_
#define FLUTTER_PLUGIN_REALM_PLUGIN_H_

#ifdef __cplusplus
#define RLM_API extern "C" __attribute__((visibility("default"))) __attribute__((used))
#else
#define RLM_API extern
#endif // __cplusplus

RLM_API const char* realm_dart_get_bundle_id(void);
RLM_API const char* realm_dart_get_app_directory(void);

#endif  // FLUTTER_PLUGIN_REALM_PLUGIN_H_
