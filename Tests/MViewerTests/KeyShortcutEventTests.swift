import AppKit
import Carbon
import XCTest
@testable import MViewer

/// Checks shifted symbols with events whose characters AppKit derives itself
/// (key code + flags, current keyboard layout), not strings the test made up.
final class KeyShortcutEventTests: XCTestCase {
    private var suiteName: String!
    private var store: ShortcutStore!

    override func setUp() {
        suiteName = "MViewerTests-\(UUID().uuidString)"
        store = ShortcutStore(defaults: UserDefaults(suiteName: suiteName)!,
                              notificationCenter: NotificationCenter())
    }

    override func tearDown() {
        UserDefaults.standard.removePersistentDomain(forName: suiteName)
    }

    func testShiftedQuestionMarkMatchesDefaultShortcut() throws {
        let event = try questionMarkEvent()
        XCTAssertEqual(event.charactersIgnoringModifiers, "?", "AppKit keeps Shift applied")
        XCTAssertEqual(KeyShortcut(event: event), KeyShortcut("?"))
        XCTAssertEqual(store.action(matching: event), .showShortcuts)
    }

    func testRecordedQuestionMarkMatchesWhenTypedAgain() throws {
        _ = NSApplication.shared
        let event = try questionMarkEvent()
        let recorder = ShortcutRecorderView(shortcut: nil, actionTitle: "Test")
        var recorded: KeyShortcut?
        recorder.onRecord = { recorded = $0 }
        XCTAssertTrue(recorder.accessibilityPerformPress()) // starts recording
        defer { ShortcutRecorderView.cancelRecording() }
        NSApp.sendEvent(event)

        let shortcut = try XCTUnwrap(recorded, "the recorder didn't get the event")
        XCTAssertEqual(shortcut, KeyShortcut("?"))
        XCTAssertEqual(shortcut.displayString, "?")
        XCTAssertEqual(store.assign(shortcut, to: .zoomIn), .showShortcuts)
        XCTAssertEqual(store.action(matching: event), .zoomIn)
    }

    // MARK: - Helpers

    /// Shift plus the key that types "?": ⇧/ on a US keyboard, another key on
    /// other layouts. Skips on layouts where "?" isn't a shifted key.
    private func questionMarkEvent() throws -> NSEvent {
        guard let keyCode = try (0..<UInt16(128)).first(where: {
            try character(for: $0, shift: true) == "?" && character(for: $0, shift: false) != "?"
        }) else { throw XCTSkip("the current keyboard layout has no shifted ?") }
        let cgEvent = try XCTUnwrap(CGEvent(keyboardEventSource: nil, virtualKey: keyCode, keyDown: true))
        cgEvent.flags = .maskShift
        return try XCTUnwrap(NSEvent(cgEvent: cgEvent))
    }

    /// What a key types according to the keyboard layout data, without AppKit.
    private func character(for keyCode: UInt16, shift: Bool) throws -> String {
        let source = TISCopyCurrentKeyboardLayoutInputSource().takeRetainedValue()
        guard let property = TISGetInputSourceProperty(source, kTISPropertyUnicodeKeyLayoutData) else {
            throw XCTSkip("the current keyboard layout has no Unicode data")
        }
        let data = Unmanaged<CFData>.fromOpaque(property).takeUnretainedValue() as Data
        var deadKeys: UInt32 = 0
        var length = 0
        var chars = [UniChar](repeating: 0, count: 4)
        let status = data.withUnsafeBytes {
            UCKeyTranslate($0.bindMemory(to: UCKeyboardLayout.self).baseAddress!, keyCode,
                           UInt16(kUCKeyActionDown), shift ? UInt32(shiftKey >> 8) : 0,
                           UInt32(LMGetKbdType()), OptionBits(1 << kUCKeyTranslateNoDeadKeysBit),
                           &deadKeys, chars.count, &length, &chars)
        }
        return status == noErr ? String(utf16CodeUnits: chars, count: length) : ""
    }
}
