import SwiftUI
import Observation

@Observable
class BookDetailViewModel {
    var book: Book
    private let repository: BookRepositoryProtocol
    var isLoading: Bool = false
    
    init(book: Book, repository: BookRepositoryProtocol = Container.shared.bookRepository) {
        
        var _book: Book
        var _meta: BookUserMeta = BookUserMeta()
        _book = book
        _book.meta = _meta
        self.book = _book
        
        
        self.repository = repository
    }
    
    func loadResource() async{
        
        isLoading = true
        
        do {
            
            let _book  = try await repository.fetchRemoteBook(id: book.id)
            if(_book != nil) {
                self.book = _book!
            }
        } catch {
            print("Dashboard Load Error: \(error)")
            await MainActor.run { self.isLoading = false }
        }
        
    }
    
    // In a real app, you would load the userMeta asynchronously
    func loadUserMeta() async {
        // userMeta = await repository.fetchUserMeta(for: book.id)
    }
    
    func updateReadingStatus(_ status: BookUserMeta.ReadingStatus) {
        book.meta!.readingStatus = status
        saveChanges()
    }
    
    func updateRating(_ rating: Int) {
        book.meta!.rating = rating
        saveChanges()
    }
    
    func updatePage(_ page: Int) {
        book.meta!.currentPage = page
        saveChanges()
    }
    
    private func saveChanges() {
        Task {
            do {
                do {
                    try await repository.updateUserMeta(book, for: book.id)
                } catch {
                    print("Failed to update book: \(error)")
                }
            }
        }
    }
}
