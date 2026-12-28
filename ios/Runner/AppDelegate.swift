import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let keyVault = KeyVault()
  private let reminders = Reminders()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Before launching ends, or a tap that started the app would be lost.
    UNUserNotificationCenter.current().delegate = reminders
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let messenger = engineBridge.applicationRegistrar.messenger()
    keyVault.attach(messenger: messenger)
    reminders.attach(messenger: messenger)
    FlutterMethodChannel(name: "spendlight/device", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        switch call.method {
        case "clock":
          result(["elapsed": Self.elapsedMilliseconds(), "boot": Self.bootSession()])
                case "keepOffBackups":
          var folder = URL(fileURLWithPath: call.arguments as? String ?? "")
          var values = URLResourceValues()
          values.isExcludedFromBackup = true
          do {
            try folder.setResourceValues(values)
            result(nil)
          } catch {
            result(FlutterError(code: "failed", message: nil, details: nil))
          }
        case "openPage":
          guard let text = call.arguments as? String, text.hasPrefix("https://"),
            let url = URL(string: text)
          else {
            result(false)
            return
          }
          UIApplication.shared.open(url) { result($0) }
        case "hasUrlScheme":
          let types = Bundle.main.object(forInfoDictionaryKey: "CFBundleURLTypes")
          let schemes = (types as? [[String: Any]] ?? [])
            .flatMap { $0["CFBundleURLSchemes"] as? [String] ?? [] }
          result(schemes.contains(call.arguments as? String ?? ""))
        case "language":
          result(Self.chosenLanguage())
        case "setLanguage":
          Self.setLanguage(call.arguments as? String)
          result(nil)
        case "place":
          // iOS no longer tells the country of the network.
          result(["timeZone": TimeZone.current.identifier])
        default:
          result(FlutterMethodNotImplemented)
        }
      }
  }

  /// The settings of iOS keep the language of each app under this name as well.
  private static let languages = "AppleLanguages"

  /// Only what was chosen for this app. Everybody else's are the phone's.
  private static func chosenLanguage() -> String? {
    guard let id = Bundle.main.bundleIdentifier,
      let own = UserDefaults.standard.persistentDomain(forName: id)?[languages] as? [String],
      let first = own.first
    else { return nil }
    return Locale(identifier: first).languageCode
  }

  private static func setLanguage(_ language: String?) {
    guard let language = language else {
      UserDefaults.standard.removeObject(forKey: languages)
      return
    }
    // With the region, or dates and money would lose it at the next start.
    let region = Locale.current.regionCode.map { "-\($0)" } ?? ""
    UserDefaults.standard.set([language + region], forKey: languages)
  }

  /// Counts while the phone sleeps, and no setting changes it.
  private static func elapsedMilliseconds() -> Int {
    var base = mach_timebase_info_data_t()
    mach_timebase_info(&base)
    let nanoseconds = Double(mach_continuous_time()) * Double(base.numer) / Double(base.denom)
    return Int(nanoseconds / 1_000_000)
  }

  /// Differs after every restart. Empty when iOS does not tell, and then a
  /// restart is noticed by the smaller elapsed time.
  private static func bootSession() -> String {
    var size = 0
    guard sysctlbyname("kern.bootsessionuuid", nil, &size, nil, 0) == 0, size > 0 else {
      return ""
    }
    var bytes = [CChar](repeating: 0, count: size)
    guard sysctlbyname("kern.bootsessionuuid", &bytes, &size, nil, 0) == 0 else { return "" }
    return String(cString: bytes)
  }
}
