import SwiftUI
import Observation

@Observable
class LoaderManager {
    var isLoading = false
    
    func show() {
        isLoading = true
    }
    
    func hide() {
        isLoading = false
    }
    
    // Helper to perform async tasks with loading state
    func perform<T>(_ action: () async throws -> T) async throws -> T {
        await MainActor.run { show() }
        defer { Task { @MainActor in hide() } }
        return try await action()
    }
    
    // Helper for non-throwing async tasks
    func perform(_ action: () async -> Void) async {
        await MainActor.run { show() }
        defer { Task { @MainActor in hide() } }
        await action()
    }
}
