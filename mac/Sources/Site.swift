import Foundation

/// The published web app the Mac app shows (the same address as the iPhone and Android apps), and the small rules
/// about it that need no window: which links stay in the app, and the colour the page sends for the title bar.
enum Site {
    static let host = "bradleycowdrey.github.io"
    static let path = "/golden-hour/"
    static let home = URL(string: "https://bradleycowdrey.github.io/golden-hour/")!

    /// Golden Hour's own pages, and the page's own blob:, data: and about: URLs. Everything else (maps, directions,
    /// the terms, GitHub, messages) opens in its own app.
    static func isOurs(_ url: URL) -> Bool {
        guard let scheme = url.scheme?.lowercased() else { return false }
        if ["about", "blob", "data"].contains(scheme) { return true }
        return scheme == "https" && url.host?.lowercased() == host && (url.path + "/").hasPrefix(path)
    }

    /// The kinds of link the page has that may open another app.
    static func opensOutside(_ url: URL) -> Bool {
        ["https", "http", "sms", "tel", "mailto", "maps"].contains(url.scheme?.lowercased() ?? "")
    }

    /// "#1a2b3c" as red, green and blue from 0 to 1, or nil.
    static func colour(_ hex: String) -> (red: Double, green: Double, blue: Double)? {
        guard hex.count == 7, hex.hasPrefix("#"), let rgb = UInt32(hex.dropFirst(), radix: 16) else { return nil }
        return (Double(rgb >> 16 & 0xFF) / 255, Double(rgb >> 8 & 0xFF) / 255, Double(rgb & 0xFF) / 255)
    }
}
