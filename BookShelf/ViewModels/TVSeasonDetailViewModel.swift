import SwiftUI
import Observation

@Observable
class TVSeasonDetailViewModel {
    var seasonDetail: SeasonDetail?
    var isLoading: Bool = false
    var errorMessage: String?
    
    private let repository: MovieRepositoryProtocol
    
    init(repository: MovieRepositoryProtocol = TMDBMovieRepository()) {
        self.repository = repository
    }
    
    func loadSeasonDetail(tvId: Int, seasonNumber: Int) async {
        isLoading = true
        errorMessage = nil
        
        do {
            seasonDetail = try await repository.fetchTVSeasonDetail(tvId: tvId, seasonNumber: seasonNumber)
        } catch {
            errorMessage = "Failed to load season details: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
}
