import Foundation

/// Deterministic UK date/time and money formatting in Europe/London time.
public enum UKFormat {
    public static let london = TimeZone(identifier: "Europe/London")!

    private static let months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]

    private static var calendar: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = london
        return cal
    }

    /// "26 Nov 2026"
    public static func date(_ date: Date) -> String {
        let c = calendar.dateComponents([.day, .month, .year], from: date)
        return "\(c.day!) \(months[c.month! - 1]) \(c.year!)"
    }

    /// "14:05"
    public static func time(_ date: Date) -> String {
        let c = calendar.dateComponents([.hour, .minute], from: date)
        return String(format: "%02d:%02d", c.hour!, c.minute!)
    }

    /// "26 Nov 2026 at 14:05"
    public static func dateTime(_ date: Date) -> String {
        "\(self.date(date)) at \(time(date))"
    }

    /// "£4.50" from pence.
    public static func pounds(pence: Int) -> String {
        let sign = pence < 0 ? "-" : ""
        let value = abs(pence)
        return "\(sign)£\(value / 100).\(String(format: "%02d", value % 100))"
    }

    /// "Just now", "12 minutes ago", "3 hours ago", "Yesterday", or a date.
    public static func relative(_ date: Date, now: Date = Date()) -> String {
        let seconds = Int(now.timeIntervalSince(date))
        switch seconds {
        case ..<60: return "Just now"
        case ..<3600:
            let m = seconds / 60
            return m == 1 ? "1 minute ago" : "\(m) minutes ago"
        case ..<86_400:
            let h = seconds / 3600
            return h == 1 ? "1 hour ago" : "\(h) hours ago"
        case ..<172_800: return "Yesterday"
        default: return self.date(date)
        }
    }
}
