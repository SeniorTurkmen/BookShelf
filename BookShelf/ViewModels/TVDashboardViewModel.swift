import Foundation
import Observation

@Observable
class TVDashboardViewModel {
    var tvSeries: [TVSeries] = []
    var searchText: String = ""
    var isLoading: Bool = false
    
    // Pagination
    var currentPage = 1
    var canLoadMore = true
    
    var isSearchShowUp: Bool = false
    
    private let repository: MovieRepositoryProtocol
    
    init(repository: MovieRepositoryProtocol = TMDBMovieRepository()) {
        self.repository = repository
    }
    
    func fetchPopular(reset: Bool = false) async {
        if reset {
            currentPage = 1
            tvSeries = []
            canLoadMore = true
        }
        
        guard canLoadMore, !isLoading else { return }
        isLoading = true
        
        do {
            let fetchedSeries = try await repository.discoverTV(sortBy: "popularity.desc", page: currentPage)
            if fetchedSeries.isEmpty {
                canLoadMore = false
            } else {
                let uniqueSeries = fetchedSeries.prefix(20).filter { $0.id != nil }
                if uniqueSeries.isEmpty {
                    canLoadMore = false
                } else {
                // Filter out duplicates that are already in the list
                let existingIDs = Set(self.tvSeries.compactMap { $0.id })
                let newUniqueSeries = uniqueSeries.filter { series in
                    guard let id = series.id else { return false }
                    return !existingIDs.contains(id)
                }
                
                if newUniqueSeries.isEmpty {
                    // If we filtered everything out, maybe just stop loading more to prevent infinite loops of fetching duplicates
                    // Or keep trying next page? For now, let's append what we have.
                    // Actually if we receive data but it's all duplicates, we effectively have nothing new to show.
                    // But we should increment page to try getting new data next time.
                    self.currentPage += 1
                } else {
                    self.tvSeries.append(contentsOf: newUniqueSeries)
                    self.currentPage += 1
                }
                }
            }
        } catch {
            print("Error fetching TV series: \(error)")
        }
        isSearchShowUp = false
        isLoading = false
    }
    
    func performSearch(reset: Bool = false) async {
        guard !searchText.isEmpty else { return }
        
        if reset {
            currentPage = 1
            tvSeries = []
            canLoadMore = true
        }
        
        guard canLoadMore, !isLoading else { return }
        isLoading = true
        
        do {
             let results = try await repository.searchTV(query: searchText, page: currentPage)
             if results.isEmpty {
                 canLoadMore = false
             } else {
                 let uniqueSeries = results.filter { $0.id != nil }
                 if uniqueSeries.isEmpty {
                     canLoadMore = false
                 } else {
                     // Filter out duplicates that are already in the list
                     let existingIDs = Set(self.tvSeries.compactMap { $0.id })
                     let newUniqueSeries = uniqueSeries.filter { series in
                         guard let id = series.id else { return false }
                         return !existingIDs.contains(id)
                     }
                     
                     if newUniqueSeries.isEmpty {
                         self.currentPage += 1
                     } else {
                         self.tvSeries.append(contentsOf: newUniqueSeries)
                         self.currentPage += 1
                     }
                 }
             }
        } catch {
            print("Error searching TV series: \(error)")
        }
        
        isSearchShowUp = true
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


