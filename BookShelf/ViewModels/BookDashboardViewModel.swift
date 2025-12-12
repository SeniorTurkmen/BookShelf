import SwiftUI
import Observation

@Observable
class BookDashboardViewModel {
    var recommendations: [Book] = []
    
    // Search
    var searchText: String = ""
    var searchResults: [Book] = []
    
    var isLoading: Bool = false
    
    
    private let repository: BookRepositoryProtocol
    
    init(repository: BookRepositoryProtocol = Container.shared.bookRepository) {
        self.repository = repository
    }
    
    func loadDashboard() {
        isLoading = true
        Task {
            do {
                recommendations = try await repository.fetchRecommendations()
                isLoading = false
            } catch {
                print("Dashboard Load Error: \(error)")
                await MainActor.run { self.isLoading = false }
            }
        }
    }
    
    func performSearch() async {
        guard !searchText.isEmpty else { return }
        isLoading = true
        
        do {
            searchResults = try await repository.searchBooks(query: searchText)
        } catch {
            print("Search Error: \(error)")
        }
        
        isLoading = false
    }
    
}
