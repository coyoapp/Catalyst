//
//  SegmentedControlUITests.swift
//  CatalystDemoUITests
//

import XCTest

final class SegmentedControlUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testTappingASegmentSelectsIt() {
        let app = XCUIApplication()
        app.launch()
        app.buttons["View Segmented Control"].firstMatch.tap()

        XCTAssertTrue(app.staticTexts["Selected index: 0"].waitForExistence(timeout: 5))

        // The screen shows several controls. The first one drives the "Selected index" text.
        let secondSegment = app.buttons["Option 2"].firstMatch
        XCTAssertFalse(secondSegment.isSelected)
        secondSegment.tap()

        XCTAssertTrue(app.staticTexts["Selected index: 1"].waitForExistence(timeout: 5))
        XCTAssertTrue(secondSegment.isSelected)
    }
}
