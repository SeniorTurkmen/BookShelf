import Foundation

struct TVSeries: Identifiable, Codable, Equatable {
    let id: Int?
    let name: String?
    let originalName: String?
    let overview: String?
    let firstAirDate: String?
    let posterPath: String?
    let backdropPath: String?
    let voteAverage: Double?
    let voteCount: Int?
    let popularity: Double?
    let genreIds: [Int]?
    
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
        case name
        case originalName = "original_name"
        case overview
        case firstAirDate = "first_air_date"
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
        case popularity
        case genreIds = "genre_ids"
    }
}
