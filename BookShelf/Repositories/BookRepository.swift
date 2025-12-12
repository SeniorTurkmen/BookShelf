import Foundation
import Combine
// import FirebaseFirestore // Uncomment when SDK is added
// import FirebaseAuth // Uncomment when SDK is added

struct GoogleBooksResponse: Codable {
    let kind: String?
    let totalItems: Int?
    let items: [Book]?
}

protocol BookRepositoryProtocol {
    func searchBooks(query: String) async throws -> [Book]
    func fetchRecommendations() async throws -> [Book]
    func fetchLibrary() async throws -> [Book]
    func addBook(_ book: Book) async throws
    func updateBook(_ book: Book) async throws
    func deleteBook(_ book: Book) async throws
}

actor MockBookRepository: BookRepositoryProtocol {
    static let shared = MockBookRepository()
    private var library: [Book] = []
    
    // Helper to fetch from Google APIs
    // Helper to fetch from Google APIs
    private func fetchFromGoogle(query: String) async throws -> [Book] {
        // Using "books.googleapis.com" to avoid TLS issues with www.googleapis.com
        let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let urlString = "https://books.googleapis.com/books/v1/volumes?q=\(encodedQuery)&printType=books&maxResults=20"
        
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(GoogleBooksResponse.self, from: data)
        return response.items ?? []
    }
    
    func searchBooks(query: String) async throws -> [Book] {
        // try await Task.sleep(for: .seconds(0.5)) // Removing delay for faster testing
        return try await fetchFromGoogle(query: query)
    }
    
    func fetchRecommendations() async throws -> [Book] {
        // Fetch generic recommendations (e.g., best sellers or a genre)
        return try await fetchFromGoogle(query: "subject:fiction&orderBy=newest")
    }
    
    func fetchLibrary() async throws -> [Book] {
        return library
    }
    
    func addBook(_ book: Book) async throws {
        if !library.contains(where: { $0.id == book.id }) {
            library.append(book)
        }
    }
    
    func updateBook(_ book: Book) async throws {
        if let index = library.firstIndex(where: { $0.id == book.id }) {
            library[index] = book
        } else {
            // Logic: If user updates a recommendation (e.g. rates it), add to library
            library.append(book)
        }
    }
    
    func deleteBook(_ book: Book) async throws {
        library.removeAll { $0.id == book.id }
    }
}

class FirestoreBookRepository: BookRepositoryProtocol {
    // let db = Firestore.firestore() // Uncomment
    
    func searchBooks(query: String) async throws -> [Book] {
        // Search always goes to Google API
        // Using "books.googleapis.com" as per discovery doc
        // Adding printType=books to ensure we get books
        let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let urlString = "https://books.googleapis.com/books/v1/volumes?q=\(encodedQuery)&printType=books&maxResults=20"
        
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(GoogleBooksResponse.self, from: data)
        return response.items ?? []
    }
    
    func fetchRecommendations() async throws -> [Book] {
        // Recommendations from Google API
        // Using subject:fiction and orderBy=newest for a 'Discover' feel
        return try await searchBooks(query: "subject:fiction&orderBy=newest")
    }
    
    func fetchLibrary() async throws -> [Book] {
        // guard let userId = Auth.auth().currentUser?.uid else { return [] }
        // let snapshot = try await db.collection("users").document(userId).collection("books").getDocuments()
        // return snapshot.documents.compactMap { try? $0.data(as: Book.self) }
        return [] // Placeholder until SDK added
    }
    
    func addBook(_ book: Book) async throws {
        try await updateBook(book)
    }
    
    func updateBook(_ book: Book) async throws {
        // guard let userId = Auth.auth().currentUser?.uid else { return }
        // try db.collection("users").document(userId).collection("books").document(book.id).setData(from: book)
    }
    
    func deleteBook(_ book: Book) async throws {
        // guard let userId = Auth.auth().currentUser?.uid else { return }
        // try await db.collection("users").document(userId).collection("books").document(book.id).delete()
    }
}
