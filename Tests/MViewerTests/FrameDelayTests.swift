import ImageIO
import XCTest
@testable import MViewer

final class FrameDelayTests: XCTestCase {
    func testNearZeroDelaysPlayAtDefaultSpeed() throws {
        XCTAssertEqual(try delay(ofGIFSavedWith: 0.01), 0.1, accuracy: 0.001)
        XCTAssertEqual(try delay(ofGIFSavedWith: 0.02), 0.02, accuracy: 0.001)
        XCTAssertEqual(try delay(ofGIFSavedWith: 0.25), 0.25, accuracy: 0.001)
    }

    private func delay(ofGIFSavedWith seconds: Double) throws -> Double {
        let context = CGContext(data: nil, width: 4, height: 4, bitsPerComponent: 8, bytesPerRow: 0,
                                space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
        let image = try XCTUnwrap(context?.makeImage())
        let data = NSMutableData()
        let gif = try XCTUnwrap(CGImageDestinationCreateWithData(data, "com.compuserve.gif" as CFString, 2, nil))
        let properties = [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFDelayTime: seconds]] as CFDictionary
        for _ in 0..<2 { CGImageDestinationAddImage(gif, image, properties) }
        XCTAssertTrue(CGImageDestinationFinalize(gif))
        return FrameAnimator.delay(source: try XCTUnwrap(CGImageSourceCreateWithData(data, nil)), index: 0)
    }
}
