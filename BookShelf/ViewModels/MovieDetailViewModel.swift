import Foundation
import Observation

@Observable
class MovieDetailViewModel {
    var movieDetail: MovieDetail?
    var isLoading = false
    var errorMessage: String?
    
    private let repository: MovieRepositoryProtocol
    
    init(repository: MovieRepositoryProtocol = TMDBMovieRepository()) {
        self.repository = repository
    }
    
    @MainActor
    func loadMovieDetail(id: Int) async {
        isLoading = true
        errorMessage = nil
        
        do {
            movieDetail = try await repository.fetchMovieDetail(id: id)
        } catch {
            errorMessage = "Failed to load movie details: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
}
