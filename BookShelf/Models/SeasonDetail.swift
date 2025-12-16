import Foundation

struct SeasonDetail: Codable, Identifiable, Equatable {
    let _id: String?
    let airDate: String?
    let episodes: [Episode]?
    let name: String?
    let overview: String?
    let id: Int?
    let posterPath: String?
    let seasonNumber: Int?
    let voteAverage: Double?
    
    var posterURL: URL? {
        guard let path = posterPath else { return nil }
        return URL(string: "\(Configuration.imageBaseURL)\(Configuration.posterSize)\(path)")
    }

    enum CodingKeys: String, CodingKey {
        case _id
        case airDate = "air_date"
        case episodes
        case name
        case overview
        case id
        case posterPath = "poster_path"
        case seasonNumber = "season_number"
        case voteAverage = "vote_average"
    }
}

struct Episode: Codable, Identifiable, Equatable {
    let airDate: String?
    let episodeNumber: Int?
    let id: Int
    let name: String?
    let overview: String?
    let productionCode: String?
    let runtime: Int?
    let seasonNumber: Int?
    let showId: Int?
    let stillPath: String?
    let voteAverage: Double?
    let voteCount: Int?
    
    var stillURL: URL? {
        guard let path = stillPath else { return nil }
        return URL(string: "\(Configuration.imageBaseURL)\(Configuration.backdropSize)\(path)")
    }
    
    // Additional properties like 'crew' or 'guest_stars' might be here in full detail, 
    // but often SeasonDetail -> Episode list is lighter than EpisodeDetail.
    // Keeping it strict to what's usually in SeasonDetail response.

    enum CodingKeys: String, CodingKey {
        case airDate = "air_date"
        case episodeNumber = "episode_number"
        case id
        case name
        case overview
        case productionCode = "production_code"
        case runtime
        case seasonNumber = "season_number"
        case showId = "show_id"
        case stillPath = "still_path"
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
    }
}
