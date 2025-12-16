import Foundation
import Observation

@Observable
class TVDetailViewModel {
    var tvDetail: TVDetail?
    // var userMeta: TVUserMeta = TVUserMeta()
    var isLoading = false
    var errorMessage: String?
    
    private let repository: MovieRepositoryProtocol
    
    init(repository: MovieRepositoryProtocol = Container.shared.movieRepository) {
        self.repository = repository
    }

    @MainActor
    func loadResource() async {
        guard let id = tvDetail?.id else { return }
        do {
            if let _tv = try await repository.fetchRemoteTVDetail(id: String(id)) {
                self.tvDetail = _tv
            }
        } catch {
             print("Remote Load Error: \(error)")
        }
    }
    
    // Updates needed if TV view supports editing. Assuming similar pattern:
    func updateWatchStatus(_ status: TVUserMeta.WatchStatus) {
        tvDetail?.meta?.watchStatus = status
        saveChanges()
    }
    
    private func saveChanges() {
        guard let tv = tvDetail, let id = tv.id else { return }
        Task {
            do {
                try await repository.updateTVUserMeta(tv, for: String(id))
            } catch {
                print("Failed to save changes: \(error)")
            }
        }
    }
    
    @MainActor
    func loadTVDetail(id: Int) async {
        isLoading = true
        errorMessage = nil
        
        do {
            tvDetail = try await repository.fetchTVDetail(id: id)
            if tvDetail?.meta == nil {
                 tvDetail?.meta = TVUserMeta()
            }
            await loadResource()
        } catch {
            errorMessage = "Failed to load TV details: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
}
