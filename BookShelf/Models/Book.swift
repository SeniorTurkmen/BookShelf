import Foundation

struct Book: Identifiable, Codable, Equatable {
    let id: String
    let volumeInfo: VolumeInfo
    
    struct VolumeInfo: Codable, Equatable {
        let title: String?
        let authors: [String]?
        let description: String?
        let pageCount: Int?
        let imageLinks: ImageLinks?
    }
    
    struct ImageLinks: Codable, Equatable {
        let thumbnail: String?
        
        var thumbnailURL: URL? {
            guard let thumbnail = thumbnail else { return nil }
            // Google Books API typically returns http, so we upgrade to https for security
            let secureURLString = thumbnail.replacingOccurrences(of: "http://", with: "https://")
            return URL(string: secureURLString)
        }
    }
    
    // Helper accessors
    var title: String {
        volumeInfo.title ?? "Unknown Title"
    }
    
    var authorText: String {
        volumeInfo.authors?.joined(separator: ", ") ?? "Unknown Author"
    }
    
    var coverURL: URL? {
        volumeInfo.imageLinks?.thumbnailURL
    }
    
    // User Properties
    var readingStatus: ReadingStatus = .toRead
    var rating: Int = 0
    var currentPage: Int = 0
    var notes: String = ""
    
    enum ReadingStatus: String, Codable, CaseIterable, Identifiable {
        case toRead = "To Read"
        case reading = "Reading"
        case finished = "Finished"
        
        var id: String { rawValue }
    }

    enum CodingKeys: String, CodingKey {
        case id
        case volumeInfo
        case readingStatus
        case rating
        case currentPage
        case notes
    }
    
    // Custom decoding to handle missing local properties (e.g. from Google Books API)
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        id = try container.decode(String.self, forKey: .id)
        volumeInfo = try container.decode(VolumeInfo.self, forKey: .volumeInfo)
        
        readingStatus = try container.decodeIfPresent(ReadingStatus.self, forKey: .readingStatus) ?? .toRead
        rating = try container.decodeIfPresent(Int.self, forKey: .rating) ?? 0
        currentPage = try container.decodeIfPresent(Int.self, forKey: .currentPage) ?? 0
        notes = try container.decodeIfPresent(String.self, forKey: .notes) ?? ""
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(volumeInfo, forKey: .volumeInfo)
        try container.encode(readingStatus, forKey: .readingStatus)
        try container.encode(rating, forKey: .rating)
        try container.encode(currentPage, forKey: .currentPage)
        try container.encode(notes, forKey: .notes)
    }
    
    // Memberwise initializer (required because we defined custom init)
    init(id: String, volumeInfo: VolumeInfo, readingStatus: ReadingStatus = .toRead, rating: Int = 0, currentPage: Int = 0, notes: String = "") {
        self.id = id
        self.volumeInfo = volumeInfo
        self.readingStatus = readingStatus
        self.rating = rating
        self.currentPage = currentPage
        self.notes = notes
    }
}
