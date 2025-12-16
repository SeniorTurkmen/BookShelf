import Foundation
import Observation

@Observable
class MovieDetailViewModel {
    var movieDetail: MovieDetail?
    // var userMeta: MovieUserMeta = MovieUserMeta() // Removed in favor of embedded meta
    var isLoading = false
    var errorMessage: String?
    
    private let repository: MovieRepositoryProtocol
    
    init(repository: MovieRepositoryProtocol = Container.shared.movieRepository) {
        self.repository = repository
    }
    
    @MainActor
    func loadResource() async {
        guard let id = movieDetail?.id else { return }
        
        do {
            if let _movie = try await repository.fetchRemoteMovieDetail(id: String(id)) {
                self.movieDetail = _movie
            }
        } catch {
             print("Remote Load Error: \(error)")
        }
    }
    
    // Updates
    func updateWatchStatus(_ status: MovieUserMeta.WatchStatus) {
        movieDetail?.meta?.watchStatus = status
        saveChanges()
    }
    
    func updateRating(_ rating: Int) {
        movieDetail?.meta?.userRating = rating
        saveChanges()
    }

    private func saveChanges() {
        guard let movie = movieDetail, let id = movie.id else { return }
        Task {
            do {
                print(movie)
                try await repository.updateMovieUserMeta(movie, for: String(id))
            } catch {
                print("Failed to save changes: \(error)")
            }
        }
    }
    
    @MainActor
    func loadMovieDetail(id: Int) async {
        isLoading = true
        errorMessage = nil
        
        
        
        do {
            movieDetail = try await repository.fetchMovieDetail(id: id)
            if movieDetail?.meta == nil {
                movieDetail?.meta = MovieUserMeta()
            }
            await loadResource()
        } catch {
            errorMessage = "Failed to load movie details: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
}
