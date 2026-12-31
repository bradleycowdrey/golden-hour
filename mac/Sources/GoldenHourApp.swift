import SwiftUI
import UserNotifications

/// Golden Hour for Mac: the web app in a window of its own, as on the iPhone and Android, with what a Mac app should
/// have around it: menus and keyboard shortcuts, the Mac's location, Calendar, reminders, the share menu, and a title bar in the
/// evening's colours. Links that leave the site open in their own apps.
@main
struct GoldenHourApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var model = WebModel()

    var body: some Scene {
        Window("Golden Hour", id: "main") {
            ZStack {
                Color(nsColor: model.sky)
                WebScreen(model: model)
                if model.failed {
                    VStack(spacing: 14) {
                        Text("Can’t reach Golden Hour").font(.title2.weight(.medium))
                        Text("Check the connection and try again.").opacity(0.8)
                        Button("Try again") { model.reload() }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.large)
                            .tint(Color(red: 0.957, green: 0.722, blue: 0.376))
                            .foregroundStyle(.black)
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(nsColor: WebModel.ink))
                }
            }
            .frame(minWidth: 400, idealWidth: 1120, minHeight: 600, idealHeight: 800)
            .background(WindowDressing(colour: model.sky))
            .preferredColorScheme(.dark)
        }
        .defaultSize(width: 1120, height: 800)
        .commands {
            CommandGroup(replacing: .appSettings) {
                Button("Settings…") { model.act("settings") }.keyboardShortcut(",")
            }
            CommandGroup(replacing: .newItem) {
                Button("Add a Place…") { model.act("add-place") }.keyboardShortcut("n")
            }
            CommandGroup(before: .toolbar) {
                Button("Today") { model.act("open-today") }.keyboardShortcut("1")
                Button("Plans") { model.act("open-plans") }.keyboardShortcut("2")
                Button("Places") { model.act("open-list") }.keyboardShortcut("3")
                Divider()
                Button("Back") { model.act("back") }.keyboardShortcut("[")
                Button("Reload") { model.reload() }.keyboardShortcut("r")
                Divider()
            }
            CommandGroup(replacing: .help) {
                Link("Golden Hour Website", destination: URL(string: "https://bradcowdrey.com/golden-hour")!)
                Link("Terms of Use and Privacy", destination: URL(string: "https://bradcowdrey.com/legal")!)
                Link("Report a Problem", destination: URL(string: "https://github.com/bradleycowdrey/golden-hour/issues")!)
            }
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate, UNUserNotificationCenterDelegate {
    func applicationWillFinishLaunching(_ notification: Notification) {
        UNUserNotificationCenter.current().delegate = self
    }

    /// A reminder that comes due while the app is open still shows.
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

/// The title bar in the page's own colour, with no line under it.
private struct WindowDressing: NSViewRepresentable {
    let colour: NSColor

    func makeNSView(context: Context) -> NSView { NSView() }
    func updateNSView(_ view: NSView, context: Context) {
        let colour = colour
        DispatchQueue.main.async {
            guard let window = view.window else { return }
            window.titlebarAppearsTransparent = true
            window.titleVisibility = .hidden
            window.titlebarSeparatorStyle = .none
            window.backgroundColor = colour
        }
    }
}
