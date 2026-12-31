import Foundation
import UserNotifications

/// "Remind me" on a plan, as in the iPhone app: notifications the Mac keeps itself, half an hour before leaving and when
/// it's time to head back. They come even when Golden Hour isn't open. macOS asks for permission the first time one is
/// turned on, never at launch.
@MainActor
final class Reminders {
    private var round: [String: Int] = [:]   // plan id → its latest change, so an earlier one can't undo it

    /// Replaces a plan's reminders with the ones in the page's message; none turns them off. `answer` hears whether
    /// notifications are allowed.
    func set(_ message: [String: Any], answer: @escaping (_ id: String, _ ok: Bool) -> Void) {
        guard let id = message["id"] as? String, let items = message["items"] as? [[String: Any]] else { return }
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: (0..<Self.most).map { "\(id)-\($0)" })
        let mine = (round[id] ?? 0) + 1
        round[id] = mine
        guard !items.isEmpty else { return }
        let requests = Self.requests(id: id, items: items, now: Date())
        Task {
            let allowed = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
            guard round[id] == mine else { return }
            if allowed { for request in requests { try? await center.add(request) } }
            answer(id, allowed)
        }
    }

    nonisolated static let most = 4

    /// The notifications for a plan's items ({ at: milliseconds, title, body }), leaving out any whose time has passed.
    nonisolated static func requests(id: String, items: [[String: Any]], now: Date) -> [UNNotificationRequest] {
        items.prefix(most).enumerated().compactMap { index, item in
            guard let at = (item["at"] as? NSNumber)?.doubleValue, let title = item["title"] as? String else { return nil }
            let wait = at / 1000 - now.timeIntervalSince1970
            guard wait > 1 else { return nil }
            let content = UNMutableNotificationContent()
            content.title = title
            content.body = item["body"] as? String ?? ""
            content.sound = .default
            content.threadIdentifier = id
            return UNNotificationRequest(identifier: "\(id)-\(index)", content: content,
                                         trigger: UNTimeIntervalNotificationTrigger(timeInterval: wait, repeats: false))
        }
    }
}
