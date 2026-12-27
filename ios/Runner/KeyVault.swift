import Flutter
import Foundation
import Security

/// Keeps small secrets, such as the database key, in the iOS Keychain.
///
/// Items never leave this device: they are not synced and not included in
/// backups. Untested on a real iPhone so far.
final class KeyVault {
  private static let channelName = "spendlight/key_vault"
  private static let service = "io.github.mvrk33.spendlight.vault"

  private struct Failure: Error {
    let code: String
    let message: String
  }

  private let queue = DispatchQueue(label: "spendlight.key_vault")

  func attach(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: Self.channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { [self] call, result in
      queue.async {
        let reply: Any?
        do {
          reply = try self.handle(call)
        } catch let failure as Failure {
          reply = FlutterError(code: failure.code, message: failure.message, details: nil)
        } catch {
          reply = FlutterError(code: "unavailable", message: nil, details: nil)
        }
        DispatchQueue.main.async { result(reply) }
      }
    }
  }

  private func handle(_ call: FlutterMethodCall) throws -> Any? {
    switch call.method {
    case "read":
      return try read(name(call)).map { FlutterStandardTypedData(bytes: $0) }
    case "create":
      try create(name(call), value(call))
    case "put":
      try put(name(call), value(call))
    case "delete":
      try remove(query(name(call)))
    case "names":
      return try names()
    case "reset":
      try remove(query(nil))
    default:
      return FlutterMethodNotImplemented
    }
    return nil
  }

  private func name(_ call: FlutterMethodCall) throws -> String {
    let arguments = call.arguments as? [String: Any]
    guard let name = arguments?["name"] as? String,
      name.range(of: "^[a-z0-9_-]{1,64}$", options: .regularExpression) != nil
    else { throw Failure(code: "invalid", message: "Invalid name") }
    return name
  }

  private func value(_ call: FlutterMethodCall) throws -> Data {
    let arguments = call.arguments as? [String: Any]
    guard let value = arguments?["value"] as? FlutterStandardTypedData else {
      throw Failure(code: "invalid", message: "Missing value")
    }
    return value.data
  }

  private func query(_ name: String?) -> [CFString: Any] {
    var query: [CFString: Any] = [
      kSecClass: kSecClassGenericPassword,
      kSecAttrService: Self.service,
      kSecAttrSynchronizable: false,
    ]
    if let name { query[kSecAttrAccount] = name }
    return query
  }

  /// A missing item is nil. Any other problem is an error, so the app can never
  /// mistake a failure for a new install.
  private func read(_ name: String) throws -> Data? {
    var request = query(name)
    request[kSecReturnData] = true
    request[kSecMatchLimit] = kSecMatchLimitOne
    var item: CFTypeRef?
    let status = SecItemCopyMatching(request as CFDictionary, &item)
    if status == errSecItemNotFound { return nil }
    try check(status)
    guard let data = item as? Data else {
      throw Failure(code: "unreadable", message: "Unexpected item")
    }
    return data
  }

  private func create(_ name: String, _ value: Data) throws {
    var item = query(name)
    item[kSecValueData] = value
    item[kSecAttrAccessible] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
    let status = SecItemAdd(item as CFDictionary, nil)
    if status == errSecDuplicateItem {
      throw Failure(code: "exists", message: "Already stored")
    }
    try check(status)
  }

  private func put(_ name: String, _ value: Data) throws {
    let changes = [kSecValueData: value] as CFDictionary
    let status = SecItemUpdate(query(name) as CFDictionary, changes)
    if status == errSecItemNotFound {
      try create(name, value)
    } else {
      try check(status)
    }
  }

  private func names() throws -> [String] {
    var request = query(nil)
    request[kSecReturnAttributes] = true
    request[kSecMatchLimit] = kSecMatchLimitAll
    var items: CFTypeRef?
    let status = SecItemCopyMatching(request as CFDictionary, &items)
    if status == errSecItemNotFound { return [] }
    try check(status)
    return (items as? [[CFString: Any]] ?? []).compactMap { $0[kSecAttrAccount] as? String }
  }

  private func remove(_ query: [CFString: Any]) throws {
    let status = SecItemDelete(query as CFDictionary)
    if status != errSecItemNotFound { try check(status) }
  }

  private func check(_ status: OSStatus) throws {
    if status != errSecSuccess {
      throw Failure(code: "unavailable", message: "Keychain status \(status)")
    }
  }
}
