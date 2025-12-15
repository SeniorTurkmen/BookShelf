import Foundation

struct Movie: Identifiable, Codable, Equatable {
    let id: Int?
    let title: String?
    let originalTitle: String?
    let overview: String?
    let releaseDate: String?
    let posterPath: String?
    let backdropPath: String?
    let voteAverage: Double?
    let voteCount: Int?
    let popularity: Double?
    let adult: Bool?
    let video: Bool?
    let genreIds: [Int]?
    
    // Identifiable Conformance safely
    // If ID is missing, we can't reliably use it for ForEach without filtering.
    // However, we return 'id ?? 0' or similar for the property wrapper if needed, 
    // but best to just use the optional.
    // SwiftUI Identifiable 'id' can be optional? No, it must be Hashable. Int? is Hashable.
    
    // Computed Properties for URLs
    var posterURL: URL? {
        guard let path = posterPath else { return nil }
        return URL(string: "\(Configuration.imageBaseURL)\(Configuration.posterSize)\(path)")
    }
    
    var backdropURL: URL? {
        guard let path = backdropPath else { return nil }
        return URL(string: "\(Configuration.imageBaseURL)\(Configuration.backdropSize)\(path)")
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case originalTitle = "original_title"
        case overview
        case releaseDate = "release_date"
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
        case popularity
        case adult
        case video
        case genreIds = "genre_ids"
    }
}
