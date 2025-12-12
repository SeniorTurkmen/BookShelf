import SwiftUI
import Observation

@Observable
class TVEpisodeDetailViewModel {
    var episodeDetail: EpisodeDetail?
    var isLoading: Bool = false
    var errorMessage: String?
    
    private let repository: MovieRepositoryProtocol
    
    init(repository: MovieRepositoryProtocol = TMDBMovieRepository()) {
        self.repository = repository
    }
    
    func loadEpisodeDetail(tvId: Int, seasonNumber: Int, episodeNumber: Int) async {
        isLoading = true
        errorMessage = nil
        
        do {
            episodeDetail = try await repository.fetchEpisodeDetail(tvId: tvId, seasonNumber: seasonNumber, episodeNumber: episodeNumber)
        } catch {
            errorMessage = "Failed to load episode details: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
}
