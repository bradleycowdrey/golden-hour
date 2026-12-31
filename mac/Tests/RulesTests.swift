import UserNotifications
import XCTest

final class RulesTests: XCTestCase {
    func testWhichLinksStay() {
        for ours in ["https://bradleycowdrey.github.io/golden-hour/", "https://bradleycowdrey.github.io/golden-hour", "https://BradleyCowdrey.github.io/golden-hour/#p=abc", "blob:https://bradleycowdrey.github.io/1", "about:blank"] {
            XCTAssertTrue(Site.isOurs(URL(string: ours)!), ours)
        }
        for other in ["https://bradleycowdrey.github.io/two-degrees/", "https://bradleycowdrey.github.io/golden-hours/", "http://bradleycowdrey.github.io/golden-hour/", "https://bradleycowdrey.github.io.example.com/golden-hour/", "https://maps.apple.com/?q=1", "sms:&body=hi", "file:///etc/hosts"] {
            XCTAssertFalse(Site.isOurs(URL(string: other)!), other)
        }
    }

    func testWhatMayOpenAnotherApp() {
        XCTAssertTrue(Site.opensOutside(URL(string: "sms:&body=hi")!))
        XCTAssertTrue(Site.opensOutside(URL(string: "https://bradcowdrey.com/legal")!))
        XCTAssertFalse(Site.opensOutside(URL(string: "file:///etc/hosts")!))
        XCTAssertFalse(Site.opensOutside(URL(string: "javascript:alert(1)")!))
    }

    func testColour() {
        XCTAssertEqual(Site.colour("#ff0080")?.red, 1)
        XCTAssertEqual(Site.colour("#ff0080")?.green, 0)
        XCTAssertNil(Site.colour("red"))
        XCTAssertNil(Site.colour("#12345"))
    }

    func testCalendarFile() throws {
        let event = try XCTUnwrap(CalendarFile(message: ["title": "Sunset at Pier; west, side", "start": 1_782_000_000_000.0, "end": 1_781_000_000_000.0,
                                                         "location": "Pier (39.75000, -105.03000)", "notes": "Leave by 7:10\nBring: water", "alarm": 30]))
        let text = event.text(now: Date(timeIntervalSince1970: 0), id: "x")
        XCTAssertTrue(text.contains("\r\nDTSTAMP:19700101T000000Z\r\n"))
        XCTAssertTrue(text.contains("\r\nDTSTART:20260621T000000Z\r\nDTEND:20260621T000000Z\r\n"), "an end before the start becomes the start")
        XCTAssertTrue(text.contains("\r\nSUMMARY:Sunset at Pier\\; west\\, side\r\n"))
        XCTAssertTrue(text.contains("\r\nDESCRIPTION:Leave by 7:10\\nBring: water\r\n"))
        XCTAssertTrue(text.contains("\r\nTRIGGER:-PT30M\r\n"))
        XCTAssertNil(CalendarFile(message: ["title": "No times"]))
    }

    func testReminders() {
        let now = Date(timeIntervalSince1970: 1000)
        let made = Reminders.requests(id: "plan", items: [["at": 900_000.0, "title": "Passed"], ["at": 1_060_000.0, "title": "Leave at 7:12", "body": "Sunset is 8:33."], ["title": "No time"]], now: now)
        XCTAssertEqual(made.map(\.identifier), ["plan-1"])
        XCTAssertEqual(made.first?.content.title, "Leave at 7:12")
        XCTAssertEqual((made.first?.trigger as? UNTimeIntervalNotificationTrigger)?.timeInterval, 60)
    }

    func testLongLinesFold() {
        let folded = CalendarFile.fold("DESCRIPTION:" + String(repeating: "é", count: 100))
        XCTAssertTrue(folded.components(separatedBy: "\r\n").allSatisfy { $0.utf8.count <= 75 })
        XCTAssertEqual(folded.replacingOccurrences(of: "\r\n ", with: ""), "DESCRIPTION:" + String(repeating: "é", count: 100))
    }
}
