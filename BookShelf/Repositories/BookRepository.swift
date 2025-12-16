import Foundation
import Combine
import FirebaseFirestore // Uncomment when SDK is added
import FirebaseAuth // Uncomment when SDK is added

struct GoogleBooksResponse: Codable {
    let kind: String?
    let totalItems: Int?
    let items: [Book]?
    let error: JSONValue?
}

protocol BookRepositoryProtocol {
    func searchBooks(query: String) async throws -> [Book]
    func fetchRecommendations() async throws -> [Book]
    func fetchLibrary() async throws -> [Book]
    // Separation of concerns: API Data (Book) vs User Data (Meta)
    // For now, keeping it simple. In real app, addBook might save both.
    func updateUserMeta(_ meta: Book, for bookId: String) async throws
    
    func fetchRemoteBook(id: String) async throws -> Book?

}

class FirestoreBookRepository: BookRepositoryProtocol {
    
    let db = Firestore.firestore() // Uncomment
    
    func searchBooks(query: String) async throws -> [Book] {
        // Search always goes to Google API
        // Using "books.googleapis.com" as per discovery doc
        // Adding printType=books to ensure we get books
        do{
            let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
            let urlString = "https://books.googleapis.com/books/v1/volumes?q=\(encodedQuery)&printType=books&maxResults=20&key=\(Configuration.googleApiKey)"
            
            guard let url = URL(string: urlString) else {
                throw URLError(.badURL)
            }
            
            let (data, _) = try await URLSession.shared.data(from: url)
            let response = try JSONDecoder().decode(GoogleBooksResponse.self, from: data)
            return response.items ?? []
        } catch let error {
            print(error)
            return []
        }
    }
    
    func fetchRecommendations() async throws -> [Book] {
        // Recommendations from Google API
        // Using subject:fiction and orderBy=newest for a 'Discover' feel
        return try await searchBooks(query: "subject:fiction&orderBy=newest")
    }
    
    func fetchLibrary() async throws -> [Book] {
        guard let userId = Auth.auth().currentUser?.uid else { return [] }
        let snapshot = try await db.collection("users").document(userId).collection("books").getDocuments()
        return snapshot.documents.compactMap { try? $0.data(as: Book.self) }
    }
    
    func updateUserMeta(_ meta: Book, for bookId: String) async throws {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        try db.collection("users").document(userId).collection("books").document(bookId).setData(from: meta, merge: true)
    }
    
    func fetchRemoteBook(id: String) async throws -> Book? {
        do{
            guard let userId = Auth.auth().currentUser?.uid else { return nil }
            return try await db.collection("users").document(userId).collection("books").document(id).getDocument(as: Book.self)
        } catch let error {
            print(error)
            return nil
        }
    }
}
