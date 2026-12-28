//
//  AccessibilityTree.swift
//  CatalystTests
//

import SwiftUI
import UIKit

/// What VoiceOver and UI tests see for one element or container.
struct AccessibilityNode {
    let label: String?
    let identifier: String?
    let traits: UIAccessibilityTraits
    /// `false` for a container that only groups other elements.
    let isElement: Bool
}

/// Reads the real accessibility tree of a SwiftUI view, not just the modifiers set on it.
///
/// Plain UIKit views such as `UILabel` report no label here, because the package tests run without
/// a host app. Test components that wrap UIKit views in the demo project instead.
@MainActor
enum AccessibilityTree {

    enum Failure: Error, CustomStringConvertible {
        case empty

        var description: String {
            "The view has no accessibility elements, so there is nothing to test."
        }
    }

    /// Returns the elements and named containers of `view`, each container before its children.
    ///
    /// Throws when nothing is found, so a test can't pass on an empty tree.
    static func nodes<Content: View>(
        of view: Content,
        timeout: TimeInterval = 5
    ) throws -> [AccessibilityNode] {
        let nodes = try AccessibilityAutomation.run {
            hostedNodes(of: view, timeout: timeout)
        }
        // Thrown only after the window is gone. SwiftUI raises internal errors while it closes, and
        // XCTest would report one of those instead.
        guard !nodes.isEmpty else { throw Failure.empty }
        return nodes
    }

    private static func hostedNodes<Content: View>(
        of view: Content,
        timeout: TimeInterval
    ) -> [AccessibilityNode] {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        let controller = UIHostingController(rootView: view)
        window.rootViewController = controller
        window.makeKeyAndVisible()
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }

        // SwiftUI builds the tree shortly after the view appears.
        let deadline = Date().addingTimeInterval(timeout)
        var nodes: [AccessibilityNode] = []
        repeat {
            RunLoop.main.run(until: Date().addingTimeInterval(0.05))
            nodes = collectNodes(from: controller.view)
        } while nodes.isEmpty && Date() < deadline

        return nodes
    }

    private static func collectNodes(from object: NSObject) -> [AccessibilityNode] {
        let node = AccessibilityNode(
            label: object.accessibilityLabel,
            identifier: identifier(of: object),
            traits: object.accessibilityTraits,
            isElement: object.isAccessibilityElement
        )
        let isRelevant = node.isElement || node.identifier != nil
        return (isRelevant ? [node] : []) + children(of: object).flatMap(collectNodes)
    }

    private static func children(of object: NSObject) -> [NSObject] {
        let elements = (object.accessibilityElements ?? []).compactMap { $0 as? NSObject }
        if elements.isEmpty, let view = object as? UIView {
            return view.subviews
        }
        return elements
    }

    /// SwiftUI's elements have an identifier but don't adopt `UIAccessibilityIdentification`, so a
    /// cast to that protocol fails and the property is read by its selector instead.
    ///
    /// SwiftUI reports a missing identifier as an empty string, which becomes `nil` here.
    private static func identifier(of object: NSObject) -> String? {
        let selector = #selector(getter: UIAccessibilityIdentification.accessibilityIdentifier)
        guard
            object.responds(to: selector),
            let identifier = object.perform(selector)?.takeUnretainedValue() as? String,
            !identifier.isEmpty
        else {
            return nil
        }
        return identifier
    }
}
