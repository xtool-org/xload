import Foundation
import CXLoad

@c @implementation package func xload_load() {
    print("[XLoad] Loading...")

    StableErasure.check()

    if ProcessInfo.processInfo.environment["XLOAD_INTERCEPT"] != "0" {
        Task { await ViewRefresher.watch() }
    }

    Task {
        do {
            try await loadWatcher()
        } catch {
            print("[XLoad] Watcher failed: \(error)")
        }
    }
}

private func loadWatcher() async throws {
    guard let watchPath = ProcessInfo.processInfo.environment["XLOAD_WATCH_DIR"]
        else { return }

    print("[XLoad] Watching for changes...")

    let reloader = FileReloader()
    try await reloader.watch(directory: watchPath)
}
