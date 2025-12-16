import Foundation

struct MovieDetail: Identifiable, Codable, Equatable {
    let id: Int?
    let title: String?
    let originalTitle: String?
    let overview: String?
    let releaseDate: String?
    let posterPath: String?
    let backdropPath: String?
    let voteAverage: Double?
    let voteCount: Int?
    let runtime: Int?
    let status: String?
    let tagline: String?
    let genres: [Genre]?
    var meta: MovieUserMeta?
    
    // Nested Responses
    let videos: VideoResponse?
    let images: ImageResponse?
    let recommendations: MovieListResponse?
    let similar: MovieListResponse?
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
        case id, title, overview, status, tagline, genres, videos, images, recommendations, similar, reviews, meta
        case originalTitle = "original_title"
        case releaseDate = "release_date"
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
        case runtime
    }
}

// MARK: - Supporting Structures

struct Genre: Codable, Equatable, Identifiable {
    let id: Int?
    let name: String?
}

struct VideoResponse: Codable, Equatable {
    let results: [Video]?
}

struct Video: Identifiable, Codable, Equatable {
    let id: String?
    let key: String?
    let name: String?
    let site: String?
    let type: String?
    
    var youtubeURL: URL? {
        guard site == "YouTube", let key = key else { return nil }
        return URL(string: "https://www.youtube.com/watch?v=\(key)")
    }
    
    var thumbnailURL: URL? {
        guard site == "YouTube", let key = key else { return nil }
        return URL(string: "https://img.youtube.com/vi/\(key)/mqdefault.jpg")
    }
    
    var embedURL: URL? {
        guard site == "YouTube", let key = key else { return nil }
        return URL(string: "https://www.youtube.com/embed/\(key)?autoplay=1")
    }
}

struct ImageResponse: Codable, Equatable {
    let backdrops: [ImageInfo]?
    let posters: [ImageInfo]?
    let logos: [ImageInfo]?
    let stills: [ImageInfo]?
}

struct ImageInfo: Codable, Equatable {
    let filePath: String?
    let width: Int?
    let height: Int?
    
    enum CodingKeys: String, CodingKey {
        case filePath = "file_path"
        case width, height
    }
    
    var url: URL? {
        guard let filePath = filePath else { return nil }
        return URL(string: "\(Configuration.imageBaseURL)\(Configuration.backdropSize)\(filePath)")
    }
}

struct ReviewResponse: Codable, Equatable {
    let results: [Review]?
}

struct Review: Identifiable, Codable, Equatable {
    let id: String?
    let author: String?
    let content: String?
    let createdAt: String?
    
    enum CodingKeys: String, CodingKey {
        case id, author, content
        case createdAt = "created_at"
    }
}

struct MovieListResponse: Codable, Equatable {
    let results: [Movie]?
}


