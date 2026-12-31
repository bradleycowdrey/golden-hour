#if SELFTEST
import AppKit
import WebKit

/// Only in the build the workflow tests (SELFTEST), never in the one it uploads: opens the published site in the real,
/// sandboxed app, walks the welcome sheet and the menus, and writes a report and pictures of the window to the app's
/// temporary folder. Prints one line per check; the last line is "SELFTEST passed" or "SELFTEST failed".
@MainActor
enum SelfTest {
    private static var bad = 0

    static func start(_ model: WebModel) { Task { await run(model); exit(bad == 0 ? 0 : 1) } }

    private static func check(_ what: String, _ ok: Bool, _ detail: String = "") {
        if !ok { bad += 1 }
        print("\(ok ? "ok" : "FAILED"): \(what)\(detail.isEmpty ? "" : " (\(detail))")")
        fflush(stdout)
    }

    private static func js(_ model: WebModel, _ body: String) async -> Any? {
        do { return try await model.web.callAsyncJavaScript(body, arguments: [:], in: nil, contentWorld: .page) } catch { return "error: \(error)" }
    }

    private static func waitFor(_ model: WebModel, _ expression: String, seconds: Int = 40) async -> Bool {
        for _ in 0..<(seconds * 4) {
            if await js(model, "return !!(\(expression))") as? Bool == true { return true }
            try? await Task.sleep(for: .milliseconds(250))
        }
        return false
    }

    private static func picture(_ model: WebModel, _ name: String) async {
        try? await Task.sleep(for: .seconds(3))
        guard let image = try? await model.web.takeSnapshot(configuration: nil), let tiff = image.tiffRepresentation,
              let png = NSBitmapImageRep(data: tiff)?.representation(using: .png, properties: [:]) else { check("picture \(name)", false); return }
        try? png.write(to: FileManager.default.temporaryDirectory.appendingPathComponent("selftest-\(name).png"))
    }

    private static func run(_ model: WebModel) async {
        check("sandboxed", ProcessInfo.processInfo.environment["APP_SANDBOX_CONTAINER_ID"] != nil)
        check("the page opens on its welcome sheet", await waitFor(model, "document.querySelector('.welcoming [data-act=agree]')"))
        await picture(model, "1-welcome")
        check("menus wait for Continue", await js(model, "return window.__goldenHourMac('settings')") as? Bool == false)
        _ = await js(model, "document.querySelector('[data-act=agree]').click()")
        check("Today shows after Continue", await waitFor(model, "document.querySelector('#view .hero')"))
        await picture(model, "2-today")
        let sky = model.sky.usingColorSpace(.sRGB) ?? WebModel.ink
        check("the title bar has the sky's colour", sky != WebModel.ink, "\(sky)")
        model.act("open-plans")
        check("the Plans menu", await waitFor(model, "document.querySelector('[data-act=open-plans][aria-current=page]')", seconds: 5))
        model.act("settings")
        check("the Settings menu", await waitFor(model, "!document.getElementById('sheetback').hidden", seconds: 5))
        await picture(model, "3-settings")
        model.act("open-list")
        check("Places, from under a sheet", await waitFor(model, "document.getElementById('sheetback').hidden && document.querySelector('[data-act=open-list][aria-current=page]')", seconds: 5))
        await picture(model, "4-places")
        check("the page can share", await js(model, "return typeof navigator.share === 'function'") as? Bool == true)
        check("location comes from the Mac", await js(model, "return !/native code/.test(String(navigator.geolocation.getCurrentPosition))") as? Bool == true)
        check("the page may offer reminders", await js(model, "return window.goldenHourApp && window.goldenHourApp.reminders") as? Bool == true)
        check("the service worker (offline)", await waitFor(model, "navigator.serviceWorker && navigator.serviceWorker.controller", seconds: 20))
        let event = CalendarFile(message: ["type": "calendar", "title": "Sunset at Sloan’s Lake", "start": 1_782_000_000_000.0, "end": 1_782_007_200_000.0, "alarm": 30])
        check("a calendar file can be written", event.flatMap { try? WebModel.write($0) } != nil)
        check("no error screen", !model.failed)
        print("pictures in \(FileManager.default.temporaryDirectory.path)")
        print("SELFTEST \(bad == 0 ? "passed" : "failed")")
        fflush(stdout)
    }
}
#endif
