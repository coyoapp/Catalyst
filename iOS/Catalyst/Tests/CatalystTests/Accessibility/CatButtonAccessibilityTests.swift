//
//  CatButtonAccessibilityTests.swift
//  CatalystTests
//

import SwiftUI
import XCTest
import Catalyst

@MainActor
final class CatButtonAccessibilityTests: XCTestCase {

    func testTextButtonIsReadAsAButtonWithItsTitle() throws {
        let nodes = try AccessibilityTree.nodes(of: CatButton(.text("Save")) {})

        XCTAssertEqual(nodes.count, 1)
        let button = try XCTUnwrap(nodes.first)
        XCTAssertTrue(button.isElement)
        XCTAssertEqual(button.label, "Save")
        XCTAssertTrue(button.traits.contains(.button))
    }

    func testAccessibilityIdentifierIsSetOnTheButton() throws {
        let nodes = try AccessibilityTree.nodes(
            of: CatButton(.text("Save"), accessibilityIdentifier: "save-button") {}
        )

        XCTAssertEqual(nodes.map(\.identifier), ["save-button"])
    }
}
