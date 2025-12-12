import Foundation
import Observation

@Observable
class TVDetailViewModel {
    var tvDetail: TVDetail?
    var isLoading = false
    var errorMessage: String?
    
    private let repository: MovieRepositoryProtocol
    
    init(repository: MovieRepositoryProtocol = TMDBMovieRepository()) {
        self.repository = repository
    }
    
    @MainActor
    func loadTVDetail(id: Int) async {
        isLoading = true
        errorMessage = nil
        
        do {
            tvDetail = try await repository.fetchTVDetail(id: id)
        } catch {
            errorMessage = "Failed to load TV details: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
}
