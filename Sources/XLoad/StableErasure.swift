import SwiftUI
import CXLoad

@available(iOS 26, macOS 26, *)
extension DebugReplaceableView {
    /// Replaces `DebugReplaceableView.init(_erasing:)`. See Hooks.m.
    ///
    /// This has to be an initializer so that its calling convention matches the original.
    @_silgen_name("xload_erase_view")
    package init<V: View>(_stablyErasing view: V) {
        // dyld doesn't redirect calls from our own image, so this uses the original initializer.
        self.init(erasing: AnyView(view))
    }
}

enum StableErasure {
    static func check() {
        guard #available(iOS 26, macOS 26, *), !xload_is_erasure_hooked() else { return }
        print("""
        [XLoad] Warning: could not hook DebugReplaceableView. The app may crash if a reload \
        changes the type of a view. Make sure that XLoad is a dylib that's loaded at launch.
        """)
    }
}
