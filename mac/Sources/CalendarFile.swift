import Foundation

/// A plan as a calendar file (RFC 5545). Calendar opens it and asks which calendar to add it to, so the app needs no
/// access to anyone's calendars.
struct CalendarFile {
    var title: String
    var start: Date
    var end: Date
    var location: String?
    var notes: String?
    var alarmMinutes: Int?

    /// The message the page sends for "Add to calendar" (addToCalendar in web/app.js); times are in milliseconds.
    init?(message: [String: Any]) {
        guard let start = (message["start"] as? NSNumber)?.doubleValue, let end = (message["end"] as? NSNumber)?.doubleValue,
              start.isFinite, end.isFinite else { return nil }
        title = message["title"] as? String ?? "Sunset"
        self.start = Date(timeIntervalSince1970: start / 1000)
        self.end = Date(timeIntervalSince1970: max(start, end) / 1000)
        location = message["location"] as? String
        notes = message["notes"] as? String
        alarmMinutes = (message["alarm"] as? NSNumber)?.intValue
    }

    func text(now: Date = Date(), id: String = UUID().uuidString) -> String {
        var lines = ["BEGIN:VCALENDAR", "VERSION:2.0", "PRODID:-//Bradley Cowdrey//Golden Hour for Mac//EN", "BEGIN:VEVENT",
                     "UID:\(id)@goldenhour", "DTSTAMP:\(Self.stamp(now))", "DTSTART:\(Self.stamp(start))", "DTEND:\(Self.stamp(end))",
                     "SUMMARY:\(Self.escape(title))"]
        if let location { lines.append("LOCATION:\(Self.escape(location))") }
        if let notes { lines.append("DESCRIPTION:\(Self.escape(notes))") }
        if let alarmMinutes, alarmMinutes >= 0 {
            lines += ["BEGIN:VALARM", "ACTION:DISPLAY", "DESCRIPTION:\(Self.escape(title))", "TRIGGER:-PT\(alarmMinutes)M", "END:VALARM"]
        }
        lines += ["END:VEVENT", "END:VCALENDAR"]
        return lines.map(Self.fold).joined(separator: "\r\n") + "\r\n"
    }

    static func stamp(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "UTC")
        f.dateFormat = "yyyyMMdd'T'HHmmss'Z'"
        return f.string(from: date)
    }

    static func escape(_ s: String) -> String {
        s.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: ";", with: "\\;").replacingOccurrences(of: ",", with: "\\,")
            .replacingOccurrences(of: "\r\n", with: "\\n").replacingOccurrences(of: "\n", with: "\\n").replacingOccurrences(of: "\r", with: "\\n")
    }

    /// Lines hold at most 75 bytes; a longer one goes on after a line break and a space, never inside a character.
    static func fold(_ line: String) -> String {
        var out = "", used = 0
        for scalar in line.unicodeScalars {
            let size = String(scalar).utf8.count
            if used + size > 75 { out += "\r\n "; used = 1 }
            out.unicodeScalars.append(scalar)
            used += size
        }
        return out
    }
}
