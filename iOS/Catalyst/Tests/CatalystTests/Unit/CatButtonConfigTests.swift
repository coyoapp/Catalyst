//
//  CatButtonConfigTests.swift
//  CatalystTests
//

import SwiftUI
import XCTest
@testable import Catalyst

/// Covers how `CatTheme.buttonConfig` picks its colors, including the whitelabel accent path.
final class CatButtonConfigTests: XCTestCase {

    /// Every slot has its own color, so a mixed-up slot fails the test.
    private let accentPalette = CatColorPalette(
        bg: Color(red: 0.1, green: 0, blue: 0),
        bgHover: Color(red: 0.2, green: 0, blue: 0),
        bgActive: Color(red: 0.3, green: 0, blue: 0),
        fill: Color(red: 0, green: 0.1, blue: 0),
        fillHover: Color(red: 0, green: 0.2, blue: 0),
        fillActive: Color(red: 0, green: 0.3, blue: 0),
        text: Color(red: 0, green: 0, blue: 0.1),
        textHover: Color(red: 0, green: 0, blue: 0.2),
        textActive: Color(red: 0, green: 0, blue: 0.3)
    )

    func testFilledPrimaryWithoutAccentUsesPrimaryTokens() {
        let config = CatTheme.buttonConfig(variant: .filled, color: .primary)

        XCTAssertEqual(config.normal.colorStyle.background, CatColors.Theme.Primary.bg)
        XCTAssertEqual(config.normal.colorStyle.foreground, CatColors.Theme.Primary.fill)
        XCTAssertEqual(config.pressed.colorStyle.background, CatColors.Theme.Primary.bgActive)
        XCTAssertEqual(config.pressed.colorStyle.foreground, CatColors.Theme.Primary.fillActive)
    }

    func testFilledPrimaryWithAccentUsesAccentPalette() {
        let config = CatTheme.buttonConfig(variant: .filled, color: .primary, accentPalette: accentPalette)

        XCTAssertEqual(config.normal.colorStyle.background, accentPalette.bg)
        XCTAssertEqual(config.normal.colorStyle.foreground, accentPalette.fill)
        XCTAssertEqual(config.hovered?.colorStyle.background, accentPalette.bgHover)
        XCTAssertEqual(config.hovered?.colorStyle.foreground, accentPalette.fillHover)
        XCTAssertEqual(config.pressed.colorStyle.background, accentPalette.bgActive)
        XCTAssertEqual(config.pressed.colorStyle.foreground, accentPalette.fillActive)
    }

    func testNonPrimaryColorsIgnoreAccentPalette() {
        let colors: [CatTheme.ColorConfig] = [
            .danger, .info, .primaryInverted, .secondary, .secondaryInverted, .success, .warning
        ]

        for color in colors {
            let config = CatTheme.buttonConfig(variant: .filled, color: color, accentPalette: accentPalette)
            let palette = color.palette()

            XCTAssertEqual(config.normal.colorStyle.background, palette.bg, "\(color)")
            XCTAssertEqual(config.normal.colorStyle.foreground, palette.fill, "\(color)")
        }
    }
}
