import Foundation

struct Book: Identifiable, Codable, Equatable {
    let id: String
    let selfLink: String? // Added to match requirement
    let volumeInfo: VolumeInfo
    var meta: BookUserMeta?
    
    struct VolumeInfo: Codable, Equatable {
        let title: String?
        let subtitle: String?
        let authors: [String]?
        let publisher: String?
        let publishedDate: String?
        let description: String?
        let pageCount: Int?
        let categories: [String]?
        let imageLinks: ImageLinks?
        let language: String?
        let previewLink: String?
    }
    
    struct ImageLinks: Codable, Equatable {
        let smallThumbnail: String?
        let thumbnail: String?
        
        var thumbnailURL: URL? {
            guard let thumbnail = thumbnail else { return nil }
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
    
    // CodingKeys for strict mapping if needed, but standard should work
    enum CodingKeys: String, CodingKey {
        case id
        case selfLink
        case volumeInfo
        case meta
    }
}
