import Foundation

struct TVDetail: Identifiable, Codable, Equatable {
    let id: Int?
    let name: String?
    let originalName: String?
    let overview: String?
    let firstAirDate: String?
    let posterPath: String?
    let backdropPath: String?
    let voteAverage: Double?
    let voteCount: Int?
    let status: String?
    let tagline: String?
    let numberOfEpisodes: Int?
    let numberOfSeasons: Int?
    let seasons: [Season]?
    let genres: [Genre]?
    var meta: TVUserMeta?

    // Nested Responses
    let videos: VideoResponse?
    let images: ImageResponse?
    let recommendations: TVListResponse?
    let similar: TVListResponse?
    let reviews: ReviewResponse?
    
    // Computed Properties
    var posterURL: URL? {
        guard let path = posterPath else { return nil }
        return URL(string: "\(Configuration.imageBaseURL)\(Configuration.posterSize)\(path)")
    }
    
    var backdropURL: URL? {
        guard let path = backdropPath else { return nil }
        return URL(string: "\(Configuration.imageBaseURL)original\(path)")
    }
    
    enum CodingKeys: String, CodingKey {
        case id, name, overview, status, tagline, genres, videos, images, recommendations, similar, reviews, seasons, meta
        case originalName = "original_name"
        case firstAirDate = "first_air_date"
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
        case numberOfEpisodes = "number_of_episodes"
        case numberOfSeasons = "number_of_seasons"
    }
}

// MARK: - Supporting Structures

struct Season: Codable, Equatable, Identifiable {
    let id: Int?
    let name: String?
    let overview: String?
    let seasonNumber: Int?
    let episodeCount: Int?
    let airDate: String?
    let posterPath: String?
    
    var posterURL: URL? {
        guard let path = posterPath else { return nil }
        return URL(string: "\(Configuration.imageBaseURL)\(Configuration.posterSize)\(path)")
    }
    
    enum CodingKeys: String, CodingKey {
        case id, name, overview
        case seasonNumber = "season_number"
        case episodeCount = "episode_count"
        case airDate = "air_date"
        case posterPath = "poster_path"
    }
}

struct TVListResponse: Codable, Equatable {
    let results: [TVSeries]?
}
