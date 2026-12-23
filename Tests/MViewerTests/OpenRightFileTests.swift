import XCTest
@testable import MViewer

/// Opening a file by a path spelled differently from the folder listing.
final class OpenRightFileTests: XCTestCase {
    private var dir: URL!

    override func setUpWithError() throws {
        // Under /var, which the folder listing returns as /private/var.
        dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("MViewerTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        for name in ["a.jpg", "b.jpg", "c.jpg", ".hidden.jpg", "logo.svg"] {
            FileManager.default.createFile(atPath: dir.appendingPathComponent(name).path, contents: Data())
        }
    }

    override func tearDownWithError() throws {
        try FileManager.default.removeItem(at: dir)
    }

    private func opened(_ path: String) -> String? {
        FileNavigator(url: URL(fileURLWithPath: dir.path + "/" + path)).current?.lastPathComponent
    }

    func testPathSpellingsFindTheFile() {
        XCTAssertEqual(opened("b.jpg"), "b.jpg")
        XCTAssertEqual(opened("./c.jpg"), "c.jpg")
    }

    func testLetterCaseFindsTheFile() throws {
        let sensitive = try dir.resourceValues(forKeys: [.volumeSupportsCaseSensitiveNamesKey])
        try XCTSkipIf(sensitive.volumeSupportsCaseSensitiveNames == true, "case-sensitive volume")
        XCTAssertEqual(opened("B.JPG"), "b.jpg")
    }

    func testSymlinkedFolderCanBeBrowsed() throws {
        let link = dir.appendingPathComponent("link")
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: dir)
        let navigator = FileNavigator(url: link.appendingPathComponent("b.jpg"))
        XCTAssertEqual(navigator.current?.lastPathComponent, "b.jpg")
        XCTAssertEqual(navigator.files.count, 3)
    }

    func testFileMissingFromListingIsAddedNotReplaced() {
        XCTAssertEqual(opened(".hidden.jpg"), ".hidden.jpg")
        XCTAssertEqual(opened("logo.svg"), "logo.svg")
    }
}
