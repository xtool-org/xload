#ifndef CXLoad_h
#define CXLoad_h

#include <stdbool.h>

// MARK: - declared in Swift

void xload_load();
// Swift also declares `xload_erase_view` but it's not cdecl

// MARK: - declared in C

/// Whether dyld redirected `DebugReplaceableView.init` to `xload_erase_view`.
bool xload_is_erasure_hooked(void);

#endif
