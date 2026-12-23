import XCTest
@testable import MViewer

final class MediaTests: XCTestCase {
    /// An extension listed only as animatable would never be opened.
    func testAnimatableExtensionsAreSupportedImages() {
        XCTAssertTrue(Media.animatableExtensions.isSubset(of: Media.imageExtensions))
    }
}
