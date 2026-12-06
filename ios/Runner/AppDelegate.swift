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
      let channel = FlutterMethodChannel(name: "koo/secure_storage", binaryMessenger: controller.binaryMessenger)
      channel.setMethodCallHandler { call, result in
        switch call.method {
        case "readToken":
          result(self.readToken())
        case "writeToken":
          guard let token = call.arguments as? String else { result(FlutterError(code: "invalid_token", message: "Token must be text", details: nil)); return }
          result(self.writeToken(token))
        case "deleteToken":
          result(self.deleteToken())
        // Generic Keychain key/value storage (used for the optional app-lock PIN).
        case "read", "write", "delete":
          guard let args = call.arguments as? [String: Any], let key = args["key"] as? String,
                key.range(of: "^[a-z_]{1,40}$", options: .regularExpression) != nil else {
            result(FlutterError(code: "invalid_key", message: "Invalid storage key", details: nil)); return
          }
          let account = "item_\(key)"
          if call.method == "read" { result(self.readItem(account)) }
          else if call.method == "delete" { result(self.deleteItem(account)) }
          else {
            guard let value = args["value"] as? String else { result(FlutterError(code: "invalid_value", message: "Value must be text", details: nil)); return }
            result(self.writeItem(account, value))
          }
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func keychainQuery(_ account: String = "access_token") -> [String: Any] {
    [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: "koo", kSecAttrAccount as String: account]
  }

  private func readToken() -> String? { readItem("access_token") }

  private func writeToken(_ token: String) -> FlutterError? { writeItem("access_token", token) }

  private func deleteToken() -> FlutterError? { deleteItem("access_token") }

  private func readItem(_ account: String) -> String? {
    var query = keychainQuery(account)
    query[kSecReturnData as String] = true
    query[kSecMatchLimit as String] = kSecMatchLimitOne
    var result: AnyObject?
    guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
          let data = result as? Data else { return nil }
    return String(data: data, encoding: .utf8)
  }

  private func writeItem(_ account: String, _ value: String) -> FlutterError? {
    let data = Data(value.utf8)
    let query = keychainQuery(account)
    let attributes: [String: Any] = [kSecValueData as String: data, kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly]
    let status = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
    if status == errSecSuccess { return nil }
    var insert = query
    attributes.forEach { insert[$0.key] = $0.value }
    let addStatus = SecItemAdd(insert as CFDictionary, nil)
    return addStatus == errSecSuccess ? nil : FlutterError(code: "secure_storage", message: "Could not save to the Keychain", details: addStatus)
  }

  private func deleteItem(_ account: String) -> FlutterError? {
    let status = SecItemDelete(keychainQuery(account) as CFDictionary)
    return status == errSecSuccess || status == errSecItemNotFound ? nil : FlutterError(code: "secure_storage", message: "Could not clear the Keychain item", details: status)
  }
}
