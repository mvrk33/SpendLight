import Flutter
import UIKit
import UserNotifications

/// Shows reminders that the open app prepared. iOS keeps them itself, so none of
/// this code runs when one is due.
///
/// Not tried on a real iPhone yet.
final class Reminders: NSObject, UNUserNotificationCenterDelegate {
  private static let category = "bills"
  private let center = UNUserNotificationCenter.current()
  private var channel: FlutterMethodChannel?

  /// What the tapped reminder wants to open, until the app has taken it.
  private var tapped: String?

  func attach(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "spendlight/reminders", binaryMessenger: messenger)
    self.channel = channel
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result)
    }
  }

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    switch call.method {
    case "status":
      center.getNotificationSettings { settings in
        let allowed = settings.authorizationStatus == .authorized
          || settings.authorizationStatus == .provisional
        DispatchQueue.main.async { result(["allowed": allowed, "stopped": false]) }
      }
    case "ask":
      center.requestAuthorization(options: [.alert, .sound]) { _, _ in
        DispatchQueue.main.async { result(nil) }
      }
    case "replace":
      guard let plan = call.arguments as? String, replace(plan) else {
        result(FlutterError(code: "failed", message: nil, details: nil))
        return
      }
      result(nil)
    case "clear":
      center.removeAllPendingNotificationRequests()
      center.removeAllDeliveredNotifications()
      result(nil)
    case "test":
      let words = call.arguments as? [String: String] ?? [:]
      let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 60, repeats: false)
      add("test", title: words["title"] ?? "", text: words["text"] ?? "", open: "", trigger)
      result(nil)
    case "openSettings":
      if let url = URL(string: UIApplication.openSettingsURLString) {
        UIApplication.shared.open(url)
      }
      result(nil)
    case "takeTap":
      result(tapped)
      tapped = nil
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func replace(_ plan: String) -> Bool {
    guard
      let json = try? JSONSerialization.jsonObject(with: Data(plan.utf8)) as? [String: Any],
      let items = json["items"] as? [[String: Any]]
    else { return false }

    // The words to show instead when previews are hidden.
    center.setNotificationCategories([
      UNNotificationCategory(
        identifier: Self.category, actions: [], intentIdentifiers: [],
        hiddenPreviewsBodyPlaceholder: json["hidden"] as? String ?? "", options: [])
    ])

    center.removeAllPendingNotificationRequests()
    var texts: [String: String] = [:]
    for item in items {
      guard
        let id = item["id"] as? Int,
        let day = item["day"] as? String,
        let minute = item["minute"] as? Int,
        let title = item["title"] as? String,
        let text = item["text"] as? String
      else { continue }
      texts["\(id)"] = title + "\n" + text
      let parts = day.split(separator: "-").compactMap { Int($0) }
      guard parts.count == 3 else { continue }
      var date = DateComponents()
      date.calendar = Calendar(identifier: .gregorian)
      date.year = parts[0]
      date.month = parts[1]
      date.day = parts[2]
      date.hour = minute / 60
      date.minute = minute % 60
      // One in the past would never be shown, but would stay in the list.
      guard let moment = date.date, moment > Date() else { continue }
      add(
        "\(id)", title: title, text: text, open: item["open"] as? String ?? "",
        UNCalendarNotificationTrigger(dateMatching: date, repeats: false))
    }
    // What is on the screen but settled, or says something else by now.
    center.getDeliveredNotifications { [center] shown in
      let old = shown.map(\.request).filter {
        $0.identifier != "test"
          && texts[$0.identifier] != $0.content.title + "\n" + $0.content.body
      }
      center.removeDeliveredNotifications(withIdentifiers: old.map(\.identifier))
    }
    return true
  }

  private func add(
    _ id: String, title: String, text: String, open: String, _ trigger: UNNotificationTrigger
  ) {
    let content = UNMutableNotificationContent()
    content.title = title
    content.body = text
    content.sound = .default
    content.categoryIdentifier = Self.category
    content.userInfo = ["open": open]
    center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
  }

  // MARK: UNUserNotificationCenterDelegate

  func userNotificationCenter(
    _ center: UNUserNotificationCenter, willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    completionHandler([.banner, .list, .sound])
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    tapped = response.notification.request.content.userInfo["open"] as? String
    channel?.invokeMethod("tapped", arguments: nil)
    completionHandler()
  }
}
