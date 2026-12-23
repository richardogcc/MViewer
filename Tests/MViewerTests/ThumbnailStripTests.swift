import AppKit
import XCTest
@testable import MViewer

final class ThumbnailStripTests: XCTestCase {
    private let files = ["a.jpg", "b.jpg", "c.jpg"].map { URL(fileURLWithPath: "/nonexistent/\($0)") }

    func testJump() throws {
        var nav = try XCTUnwrap(FileNavigator(list: files))
        XCTAssertEqual(nav.jump(to: 2), files[2])
        XCTAssertEqual(nav.index, 2)
        XCTAssertNil(nav.jump(to: 3))
        XCTAssertEqual(nav.index, 2, "an invalid jump doesn't move")
    }

    func testCellsReportSelectionAndPresses() throws {
        _ = NSApplication.shared
        let strip = ThumbnailStripView(frame: NSRect(x: 0, y: 0, width: 600, height: ThumbnailStripView.height))
        var picked: Int?
        strip.onSelect = { picked = $0 }
        strip.show(files: files, current: 0)
        defer { strip.clear() }

        strip.setCurrent(1)
        XCTAssertFalse(try cell("a.jpg", in: strip).isAccessibilitySelected())
        XCTAssertTrue(try cell("b.jpg", in: strip).isAccessibilitySelected())
        XCTAssertTrue(try cell("c.jpg", in: strip).accessibilityPerformPress())
        XCTAssertEqual(picked, 2)
    }

    private func cell(_ name: String, in view: NSView) throws -> NSView {
        func find(_ view: NSView) -> NSView? {
            view.accessibilityLabel() == name ? view : view.subviews.lazy.compactMap(find).first
        }
        return try XCTUnwrap(find(view), "no cell for \(name)")
    }
}
