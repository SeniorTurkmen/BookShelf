import Foundation

struct EpisodeDetail: Codable, Identifiable, Equatable {
    let airDate: String?
    let episodeNumber: Int?
    let id: Int
    let name: String?
    let overview: String?
    let productionCode: String?
    let runtime: Int?
    let seasonNumber: Int?
    let stillPath: String?
    let voteAverage: Double?
    let voteCount: Int?
    
    // Nested Responses
    let videos: VideoResponse?
    let images: ImageResponse?
    
    // Additional fields often in detailed response
    let guestStars: [CastMember]?
    let crew: [CrewMember]?
    
    var stillURL: URL? {
        guard let path = stillPath else { return nil }
        return URL(string: "\(Configuration.imageBaseURL)original\(path)")
    }
    
    enum CodingKeys: String, CodingKey {
        case airDate = "air_date"
        case episodeNumber = "episode_number"
        case id
        case name
        case overview
        case productionCode = "production_code"
        case runtime
        case seasonNumber = "season_number"
        case stillPath = "still_path"
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
        case guestStars = "guest_stars"
        case videos, images
        case crew
    }
}

struct CastMember: Codable, Identifiable, Equatable {
    let id: Int
    let name: String?
    let character: String?
    let profilePath: String?
    
    var profileURL: URL? {
        guard let path = profilePath else { return nil }
        return URL(string: "\(Configuration.imageBaseURL)w200\(path)")
    }
    
    enum CodingKeys: String, CodingKey {
        case id, name, character
        case profilePath = "profile_path"
    }
}

struct CrewMember: Codable, Identifiable, Equatable {
    let id: Int
    let name: String?
    let job: String?
    let department: String?
    let profilePath: String?
    
    var profileURL: URL? {
        guard let path = profilePath else { return nil }
        return URL(string: "\(Configuration.imageBaseURL)w200\(path)")
    }
    
    enum CodingKeys: String, CodingKey {
        case id, name, job, department
        case profilePath = "profile_path"
    }
}
