import SwiftUI
import SwiftUISPI

// Based on https://github.com/tornikegomareli/swapify/blob/7215c11/Agent/Refresh/SwiftUIRefresh.m
// MIT license

/// Re-renders all SwiftUI content in the app after new code is injected.
///
/// SwiftUI doesn't know when Injection replaces the implementation of a view's `body`, so we
/// have to nudge it. We do this with the same steps as `AppPreviewHost.invalidateEverything()`,
/// which is what Xcode Previews uses, except that we skip `GraphHost.incrementPhase()` because
/// starting a new phase resets all `@State`.
@MainActor
enum ViewRefresher {
    static func watch() async {
        let notifications = NotificationCenter.default
            .notifications(named: .init("INJECTION_BUNDLE_NOTIFICATION"))
            .map { _ in }
        for await _ in notifications {
            refresh()
        }
    }

    static func refresh() {
        guard let invalidateAllValues else {
            print("[XLoad] Cannot refresh views: AttributeGraph SPI is unavailable")
            return
        }

        // clears the cache used by lazy containers
        if #_hasSymbol(debugReplaceableViewInvalidateEverything) {
            debugReplaceableViewInvalidateEverything()
        }

        for view in hostingViews() {
            guard #_hasSymbol(view.viewGraph) else { return logUnavailable() }
            let host = view.viewGraph()
            guard #_hasSymbol(host.graph),
                  #_hasSymbol(host.emptyTransaction),
                  #_hasSymbol(host.flushTransactions)
                else { return logUnavailable() }
            invalidateAllValues(host.graph())
            host.emptyTransaction(Transaction())
            host.flushTransactions()
        }
    }

    private static func logUnavailable() {
        print("[XLoad] Cannot refresh views: SwiftUI SPI is unavailable")
    }

    // AttributeGraph is a private framework without a stub in the SDK, so we can't link against it.
    private static let invalidateAllValues: (@convention(c) (AnyObject) -> Void)? = {
        let rtldDefault = UnsafeMutableRawPointer(bitPattern: -2)
        guard let symbol = dlsym(rtldDefault, "AGGraphInvalidateAllValues") else { return nil }
        return unsafeBitCast(symbol, to: (@convention(c) (AnyObject) -> Void).self)
    }()
}

// MARK: - Finding hosting views

extension ViewRefresher {
    private static func hostingViews() -> [HostingViewSPI] {
        var visited: Set<ObjectIdentifier> = []
        var hosts: [HostingViewSPI] = []

        func visit(_ view: PlatformView) {
            guard visited.insert(ObjectIdentifier(view)).inserted else { return }
            if isHostingView(view) {
                hosts.append(unsafeBitCast(view as AnyObject, to: HostingViewSPI.self))
            }
            view.subviews.forEach(visit)
        }

        // views that are offscreen, such as earlier screens in a navigation stack, aren't in
        // the window's view hierarchy. We can still reach them via their view controllers.
        func visit(_ controller: PlatformViewController) {
            guard visited.insert(ObjectIdentifier(controller)).inserted else { return }
            if let view = controller.viewIfLoaded { visit(view) }
            controller.children.forEach(visit)
            #if canImport(UIKit)
            if let presented = controller.presentedViewController { visit(presented) }
            #endif
        }

        #if canImport(UIKit)
        let windows = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
        for window in windows {
            visit(window)
            if let controller = window.rootViewController { visit(controller) }
        }
        #else
        for window in NSApplication.shared.windows {
            // the frame view, which also includes the titlebar and toolbar
            if let view = window.contentView { visit(view.superview ?? view) }
            if let controller = window.contentViewController { visit(controller) }
        }
        #endif

        return hosts
    }

    /// Whether `view` is a `_UIHostingView` or `NSHostingView`, or a subclass of one.
    ///
    /// These are generic so we can't use `is`.
    private static func isHostingView(_ view: PlatformView) -> Bool {
        #if canImport(UIKit)
        let name = "_UIHostingView"
        #else
        let name = "NSHostingView"
        #endif
        return sequence(first: object_getClass(view), next: { class_getSuperclass($0) })
            .contains { cls in cls.map { NSStringFromClass($0).contains(name) } ?? false }
    }
}

#if canImport(UIKit)
private typealias PlatformViewController = UIViewController
#else
private typealias PlatformViewController = NSViewController
#endif
