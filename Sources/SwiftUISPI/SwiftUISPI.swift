// Forward declarations of the private SwiftUI entrypoints that we use to re-render views.
//
// These are ordinary Swift methods whose symbols are exported by SwiftUI[Core]. Declaring
// them on stand-in classes with @_silgen_name gives us the right calling convention
// (including `self`) and memory management without needing C or assembly shims.
//
// This has to be its own module because @_weakLinked only applies across module boundaries.
// Check for availability with `#_hasSymbol` before use: weak linking means that if a future
// OS removes one of these we lose view updates, rather than crashing the app at launch.

import SwiftUI

#if canImport(UIKit)
import UIKit
package typealias PlatformView = UIView
#else
import AppKit
package typealias PlatformView = NSView
#endif

/// Stand-in for `_UIHostingView` / `NSHostingView`.
///
/// This must inherit from the platform view so that Swift uses ObjC reference counting.
package final class HostingViewSPI: PlatformView {}

extension HostingViewSPI {
    #if canImport(UIKit)
    @_weakLinked
    @_silgen_name("$s7SwiftUI14_UIHostingViewC9viewGraphAA0dF0Cvg")
    package func viewGraph() -> GraphHostSPI
    #else
    @_weakLinked
    @_silgen_name("$s7SwiftUI13NSHostingViewC9viewGraphAA0dF0Cvg")
    package func viewGraph() -> GraphHostSPI
    #endif
}

/// Stand-in for `SwiftUI.GraphHost`, the superclass of `ViewGraph`.
package final class GraphHostSPI {
    private init() {}
}

extension GraphHostSPI {
    /// Returns an `AGGraphRef`.
    @_weakLinked
    @_silgen_name("$s7SwiftUI9GraphHostC5graphSo10AGGraphRefavg")
    package func graph() -> AnyObject

    @_weakLinked
    @_silgen_name("$s7SwiftUI9GraphHostC16emptyTransactionys6UInt32VAA0F0VF")
    @discardableResult
    package func emptyTransaction(_ transaction: Transaction) -> UInt32

    @_weakLinked
    @_silgen_name("$s7SwiftUI9GraphHostC17flushTransactionsyyF")
    package func flushTransactions()
}

/// `DebugReplaceableView.invalidateEverything()`. iOS 26+, macOS 26+.
@_weakLinked
@_silgen_name("$s7SwiftUI20DebugReplaceableViewV20invalidateEverythingyyFZ")
package func debugReplaceableViewInvalidateEverything()
