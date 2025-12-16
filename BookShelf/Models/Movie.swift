import Foundation

struct Movie: Identifiable, Codable, Equatable {
    let id: Int?
    let title: String?
    let originalTitle: String?
    let overview: String?
    let releaseDate: String? // TMDB uses release_date
    let posterPath: String?
    let backdropPath: String?
    let voteAverage: Double?
    let voteCount: Int?
    let popularity: Double?
    let adult: Bool?
    let video: Bool?
    let genreIds: [Int]?
    let runtime: Int? // Added
    let genres: [Genre]? // Added (Full detail might include genres object)
    
    // Nested structs if needed for Genres
    struct Genre: Codable, Equatable, Identifiable {
        let id: Int
        let name: String
    }
    
    // Identifiable Conformance safely
    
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
        case runtime
        case genres
    }
}
