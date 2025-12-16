import Foundation

struct BookUserMeta: Codable, Equatable {
    var readingStatus: ReadingStatus = .toRead
    var rating: Int = 0
    var currentPage: Int = 0
    var startDate: Date?
    var notes: String = ""
    
    enum ReadingStatus: String, Codable, CaseIterable, Identifiable {
        case toRead = "To Read"
        case reading = "Reading"
        case finished = "Finished"
        
        var id: String { rawValue }
    }
}
