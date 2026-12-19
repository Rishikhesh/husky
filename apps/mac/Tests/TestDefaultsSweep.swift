import Foundation
import XCTest

/// `removePersistentDomain(forName:)` empties a suite but leaves its .plist
/// in ~/Library/Preferences, so every run left dozens of empty files behind.
/// When the bundle finishes, delete the UUID-named ones this run created.
/// Loaded as the bundle's NSPrincipalClass (project.yml).
@objc(TestDefaultsSweep)
@MainActor
final class TestDefaultsSweep: NSObject, XCTestObservation {
    private let folder = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/Preferences", isDirectory: true)
    private let uuid = "[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}"
    private var before: Set<String> = []

    override init() {
        super.init()
        before = names()
        XCTestObservationCenter.shared.addTestObserver(self)
    }

    func testBundleDidFinish(_ testBundle: Bundle) {
        for name in names().subtracting(before)
        where name.hasSuffix(".plist") && name.range(of: uuid, options: .regularExpression) != nil {
            try? FileManager.default.removeItem(at: folder.appendingPathComponent(name))
        }
    }

    private func names() -> Set<String> {
        Set((try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? [])
    }
}
