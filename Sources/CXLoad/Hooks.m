#import <dlfcn.h>
#import "CXLoad.h"

// When targeting iOS 26+, OpaqueTypeErasure wraps view bodies in DebugReplaceableView. On
// OS 26, DebugReplaceableView can crash if the type of the view that it wraps changes, which
// happens whenever a reload adds a modifier, for example. We work around this by redirecting
// its initializer to one that always wraps an AnyView. See StableErasure.swift.
//
// dyld reads this section when the process launches, and applies it to every image other than
// this one, including images that are loaded later on. It's only honored if we're in a dylib
// that's loaded at launch, i.e. one that's linked or passed in DYLD_INSERT_LIBRARIES.

// DebugReplaceableView.init<V: View>(_erasing: V)
extern const void DebugReplaceableView_init
    __asm__("_$s7SwiftUI20DebugReplaceableViewV8_erasingACx_tcAA0E0RzlufC")
    __attribute__((weak_import)); // iOS 26+

// declared in Swift, not cdecl
extern const void xload_erase_view;

__attribute__((used, section("__DATA,__interpose")))
static const struct {
    const void *replacement;
    const void *replacee;
} interposers[] = {
    { &xload_erase_view, &DebugReplaceableView_init },
};

bool xload_is_erasure_hooked(void) {
    // dlsym takes interposing into account, unlike direct references from this image
    return dlsym(RTLD_DEFAULT, "$s7SwiftUI20DebugReplaceableViewV8_erasingACx_tcAA0E0RzlufC")
        == &xload_erase_view;
}
