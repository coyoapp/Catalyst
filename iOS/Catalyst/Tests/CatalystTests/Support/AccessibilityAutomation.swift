//
//  AccessibilityAutomation.swift
//  CatalystTests
//

import Foundation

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

    private typealias Getter = @convention(c) () -> Int32
    private typealias Setter = @convention(c) (Int32) -> Void

    /// Runs `body` with the accessibility tree switched on, then restores the previous value.
    ///
    /// The setting applies to the whole simulator, so it must not stay on after a test.
    static func run<Result>(_ body: () throws -> Result) throws -> Result {
        let isEnabled = try function("_AXSAutomationEnabled", as: Getter.self)
        let setEnabled = try function("_AXSSetAutomationEnabled", as: Setter.self)

        let previousValue = isEnabled()
        setEnabled(1)
        defer { setEnabled(previousValue) }

        return try body()
    }

    private static func function<Function>(_ name: String, as type: Function.Type) throws -> Function {
        guard
            let library = dlopen("/usr/lib/libAccessibility.dylib", RTLD_NOW),
            let symbol = dlsym(library, name)
        else {
            throw Failure.functionNotFound(name)
        }
        // Approved exception to the "no unchecked casts" rule: `dlsym` returns an untyped pointer,
        // and this is the only way to call it as a function from Swift.
        return unsafeBitCast(symbol, to: type)
    }
}
