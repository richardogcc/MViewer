import AppKit
import XCTest
@testable import MViewer

final class ZoomDeltaTests: XCTestCase {
    func testWheelNotchesAreScaledWithinLimits() throws {
        XCTAssertEqual(try zoomDelta(lines: 0.1), 10, accuracy: 0.01)
        XCTAssertEqual(try zoomDelta(lines: -0.1), -10, accuracy: 0.01)
        XCTAssertEqual(try zoomDelta(lines: 3), 30, accuracy: 0.01)
        XCTAssertEqual(try zoomDelta(lines: 40), 100, accuracy: 0.01)
        XCTAssertEqual(try zoomDelta(lines: 0), 0)
    }

    func testTrackpadDeltasAreUnchanged() throws {
        let scroll = try XCTUnwrap(CGEvent(scrollWheelEvent2Source: nil, units: .pixel,
                                           wheelCount: 1, wheel1: 7, wheel2: 0, wheel3: 0))
        let event = try XCTUnwrap(NSEvent(cgEvent: scroll))
        XCTAssertTrue(event.hasPreciseScrollingDeltas)
        XCTAssertEqual(event.zoomDelta, event.scrollingDeltaY)
    }

    private func zoomDelta(lines: Double) throws -> CGFloat {
        let scroll = try XCTUnwrap(CGEvent(scrollWheelEvent2Source: nil, units: .line,
                                           wheelCount: 1, wheel1: lines == 0 ? 0 : 1, wheel2: 0, wheel3: 0))
        scroll.setDoubleValueField(.scrollWheelEventFixedPtDeltaAxis1, value: lines)
        let event = try XCTUnwrap(NSEvent(cgEvent: scroll))
        XCTAssertFalse(event.hasPreciseScrollingDeltas)
        return event.zoomDelta
    }
}
