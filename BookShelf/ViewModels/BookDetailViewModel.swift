import SwiftUI
import Observation

@Observable
class BookDetailViewModel {
    var book: Book
    private let repository: BookRepositoryProtocol
    
    init(book: Book, repository: BookRepositoryProtocol = Container.shared.bookRepository) {
        self.book = book
        self.repository = repository
    }
    
    func updateReadingStatus(_ status: Book.ReadingStatus) {
        book.readingStatus = status
        saveChanges()
    }
    
    func updateRating(_ rating: Int) {
        book.rating = rating
        saveChanges()
    }
    
    func updatePage(_ page: Int) {
        book.currentPage = page
        saveChanges()
    }
    
    private func saveChanges() {
        Task {
            do {
                try await repository.updateBook(book)
            } catch {
                print("Failed to update book: \(error)")
            }
        }
    }
}
