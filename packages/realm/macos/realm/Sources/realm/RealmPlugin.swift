import Cocoa
import FlutterMacOS
// With Swift Package Manager the native code is a separate module.
// With CocoaPods it is part of this one.
#if SWIFT_PACKAGE
import realm_native
#endif

public class RealmPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    // Dart looks these up by name. Referencing them keeps the linker from
    // dropping them when the plugin is linked statically.
    _ = realm_dart_get_bundle_id()
    _ = realm_dart_get_app_directory()
    let channel = FlutterMethodChannel(name: "realm", binaryMessenger: registrar.messenger)
    let instance = RealmPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getPlatformVersion":
      result("macOS " + ProcessInfo.processInfo.operatingSystemVersionString)
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}
