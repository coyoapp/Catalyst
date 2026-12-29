//
//  AccessibilityAutomation.swift
//  CatalystTests
//

import CatalystTestSupport

/// Switches on the accessibility tree for tests.
///
/// SwiftUI only builds its accessibility tree while something like VoiceOver or a UI test needs it.
/// Unit tests have neither, so this calls a private system function, the same one the open source
/// AccessibilitySnapshot library uses. It is test-only code and never part of the Catalyst library.
enum AccessibilityAutomation {

    enum Failure: Error, CustomStringConvertible {
        case functionNotFound(String)

        var description: String {
            switch self {
            case .functionNotFound(let name):
                return "\(name) was not found. This iOS version may have renamed or removed it."
            }
        }
    }

    /// Runs `body` with the accessibility tree switched on, then restores the previous value.
    ///
    /// The setting applies to the whole simulator, so it must not stay on after a test.
    static func run<Result>(_ body: () throws -> Result) throws -> Result {
        var previousValue: Int32 = 0
        guard CatAccessibilityAutomationGet(&previousValue) else {
            throw Failure.functionNotFound("_AXSAutomationEnabled")
        }
        guard CatAccessibilityAutomationSet(1) else {
            throw Failure.functionNotFound("_AXSSetAutomationEnabled")
        }
        defer { CatAccessibilityAutomationSet(previousValue) }

        return try body()
    }
}
