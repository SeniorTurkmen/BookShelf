import Foundation
import Observation

@Observable
class MovieDashboardViewModel {
    var movies: [Movie] = []
    var searchText: String = ""
    var isLoading: Bool = false
    var isSearchShowup: Bool = false
    
    // Pagination
    var currentPage = 1
    var canLoadMore = true
    
    // In a real app, inject this via dependency injection
    private let repository: MovieRepositoryProtocol
    
    init(repository: MovieRepositoryProtocol = TMDBMovieRepository()) {
        self.repository = repository
    }
    
    func fetchPopular(reset: Bool = false) async {
        if reset {
            currentPage = 1
            movies = []
            canLoadMore = true
        }
        
        guard canLoadMore, !isLoading else { return }
        isLoading = true
        
        do {
            // Using discoverMovies with default "popularity.desc" as requested
            let fetchedMovies = try await repository.discoverMovies(sortBy: "popularity.desc", page: currentPage)
            if fetchedMovies.isEmpty {
                canLoadMore = false
            } else {
                let uniqueMovies = fetchedMovies.prefix(20).filter { $0.id != nil }
                if uniqueMovies.isEmpty {
                    canLoadMore = false
                } else {
                    self.movies.append(contentsOf: uniqueMovies)
                    self.currentPage += 1
                }
            }
        } catch {
            print("Error fetching movies: \(error)")
        }
        
        isSearchShowup = false
        isLoading = false
    }
    
    func performSearch(reset: Bool = false) async {
        guard !searchText.isEmpty else { return }
        
        if reset {
            currentPage = 1
            movies = []
            canLoadMore = true
        }
        
        guard canLoadMore, !isLoading else { return }
        isLoading = true
        
        do {
            let results = try await repository.searchMovies(query: searchText, page: currentPage)
             if results.isEmpty {
                 canLoadMore = false
             } else {
                 let uniqueMovies = results.filter { $0.id != nil }
                 if uniqueMovies.isEmpty {
                     canLoadMore = false
                 } else {
                     self.movies.append(contentsOf: uniqueMovies)
                     self.currentPage += 1
                 }
             }
        } catch {
            print("Error searching movies: \(error)")
        }
        
        isSearchShowup = true
        isLoading = false
    }
    
    func loadMore() async {
        if searchText.isEmpty {
            await fetchPopular()
        } else {
            await performSearch()
        }
    }
}
