import Foundation

class Container {
    static let shared = Container()
    
    // Switch to FirestoreBookRepository() when ready
    let bookRepository: BookRepositoryProtocol = MockBookRepository.shared
    
    private init() {}
}
