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
    let numberOfEpisodes: Int? // Added
    let numberOfSeasons: Int? // Added
    let seasons: [Season]? // Added
    
    // Nested Season struct (lite version often in details, but user asked for strict TVSeries model matching /tv/{id})
    // Note: /discover/tv returns list items without seasons. /tv/{id} returns details WITH seasons.
    // The merged model approach treats them as optional.
    
    struct Season: Codable, Identifiable, Equatable {
        let id: Int
        let name: String
        let seasonNumber: Int
        let episodeCount: Int?
        let posterPath: String?
        
        var posterURL: URL? {
            guard let path = posterPath else { return nil }
            return URL(string: "\(Configuration.imageBaseURL)\(Configuration.posterSize)\(path)")
        }
        
        enum CodingKeys: String, CodingKey {
            case id
            case name
            case seasonNumber = "season_number"
            case episodeCount = "episode_count"
            case posterPath = "poster_path"
        }
    }
    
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
        case numberOfEpisodes = "number_of_episodes"
        case numberOfSeasons = "number_of_seasons"
        case seasons
    }
}
