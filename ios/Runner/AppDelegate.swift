import Flutter
import UIKit
import Security

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(name: "shop_inventory/secure_storage", binaryMessenger: controller.binaryMessenger)
      channel.setMethodCallHandler { call, result in
        switch call.method {
        case "readToken":
          result(self.readToken())
        case "writeToken":
          guard let token = call.arguments as? String else { result(FlutterError(code: "invalid_token", message: "Token must be text", details: nil)); return }
          result(self.writeToken(token))
        case "deleteToken":
          result(self.deleteToken())
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func keychainQuery() -> [String: Any] {
    [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: "shop_inventory", kSecAttrAccount as String: "access_token"]
  }

  private func readToken() -> String? {
    var query = keychainQuery()
    query[kSecReturnData as String] = true
    query[kSecMatchLimit as String] = kSecMatchLimitOne
    var result: AnyObject?
    guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
          let data = result as? Data else { return nil }
    return String(data: data, encoding: .utf8)
  }

  private func writeToken(_ token: String) -> FlutterError? {
    let data = Data(token.utf8)
    let query = keychainQuery()
    let attributes: [String: Any] = [kSecValueData as String: data, kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly]
    let status = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
    if status == errSecSuccess { return nil }
    var insert = query
    attributes.forEach { insert[$0.key] = $0.value }
    let addStatus = SecItemAdd(insert as CFDictionary, nil)
    return addStatus == errSecSuccess ? nil : FlutterError(code: "secure_storage", message: "Could not save the access token", details: addStatus)
  }

  private func deleteToken() -> FlutterError? {
    let status = SecItemDelete(keychainQuery() as CFDictionary)
    return status == errSecSuccess || status == errSecItemNotFound ? nil : FlutterError(code: "secure_storage", message: "Could not clear the access token", details: status)
  }
}
