#import <Foundation/Foundation.h>

#import "realm_plugin.h"

#include <string>
#include <sstream>


static std::string bundleId;

RLM_API const char* realm_dart_get_bundle_id() {
    if (bundleId.empty()) {
#ifdef BUNDLE_ID
        // CocoaPods passes in the name from the app's pubspec.yaml
        bundleId = BUNDLE_ID;
#else
        // Swift Package Manager cannot, so use the application's bundle identifier
        @autoreleasepool {
            NSString *identifier = NSBundle.mainBundle.bundleIdentifier;
            bundleId = identifier ? identifier.UTF8String : "realm_bundle_id";
        }
#endif
    }
    return bundleId.c_str();
}
