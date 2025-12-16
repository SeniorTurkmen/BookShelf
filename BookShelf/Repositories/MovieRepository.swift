import Foundation
import FirebaseFirestore
import FirebaseAuth

var lang = "en-US"

struct TMDBResponse<T: Codable>: Codable {
    let page: Int?
    let results: [T]?
    let totalPages: Int?
    let totalResults: Int?
    
    enum CodingKeys: String, CodingKey {
        case page
        case results
        case totalPages = "total_pages"
        case totalResults = "total_results"
    }
}

protocol MovieRepositoryProtocol {
    func fetchNowPlaying() async throws -> [Movie]
    func searchMovies(query: String, page: Int) async throws -> [Movie]
    func discoverMovies(sortBy: String, page: Int) async throws -> [Movie]
    func fetchMovieDetail(id: Int) async throws -> MovieDetail
    func discoverTV(sortBy: String, page: Int) async throws -> [TVSeries]
    func fetchTVDetail(id: Int) async throws -> TVDetail
    func searchTV(query: String, page: Int) async throws -> [TVSeries]
    func fetchTVSeasonDetail(tvId: Int, seasonNumber: Int) async throws -> SeasonDetail
    func fetchEpisodeDetail(tvId: Int, seasonNumber: Int, episodeNumber: Int) async throws -> EpisodeDetail
    
    func updateMovieUserMeta(_ movie: MovieDetail, for movieId: String) async throws
    func fetchRemoteMovieDetail(id: String) async throws -> MovieDetail?
    
    func updateTVUserMeta(_ tv: TVDetail, for tvId: String) async throws
    func fetchRemoteTVDetail(id: String) async throws -> TVDetail?
}

extension MovieRepositoryProtocol {
    func searchMovies(query: String) async throws -> [Movie] {
        return try await searchMovies(query: query, page: 1)
    }
    
    func searchTV(query: String) async throws -> [TVSeries] {
        return try await searchTV(query: query, page: 1)
    }
    
    func discoverMovies(sortBy: String) async throws -> [Movie] {
        return try await discoverMovies(sortBy: sortBy, page: 1)
    }
    
    func discoverTV(sortBy: String) async throws -> [TVSeries] {
        return try await discoverTV(sortBy: sortBy, page: 1)
    }
}

enum TMDBEndpoint {
    case nowPlaying
    case search(query: String, page: Int)
    case discover(sortBy: String, page: Int)
    case movieDetail(id: Int, appendToResponse: [String])
    case discoverTV(sortBy: String, page: Int)
    case tvDetail(id: Int, appendToResponse: [String])
    case searchTV(query: String, page: Int)
    case tvSeasonDetail(tvId: Int, seasonNumber: Int)
    case episodeDetail(tvId: Int, seasonNumber: Int, episodeNumber: Int)
    
    var path: String {
        switch self {
        case .nowPlaying: return "/movie/now_playing"
        case .search: return "/search/movie"
        case .discover: return "/discover/movie"
        case .movieDetail(let id, _): return "/movie/\(id)"
        case .discoverTV: return "/discover/tv"
        case .tvDetail(let id, _): return "/tv/\(id)"
        case .searchTV: return "/search/tv"
        case .tvSeasonDetail(let tvId, let seasonNumber): return "/tv/\(tvId)/season/\(seasonNumber)"
        case .episodeDetail(let tvId, let seasonNumber, let episodeNumber): return "/tv/\(tvId)/season/\(seasonNumber)/episode/\(episodeNumber)"
        }
    }
    
    var queryItems: [URLQueryItem] {
        switch self {
        case .nowPlaying:
            return []
        case .search(let query, let page):
            return [
                URLQueryItem(name: "query", value: query),
                URLQueryItem(name: "page", value: String(page)),
                URLQueryItem(name: "include_adult", value: "false"),
                URLQueryItem(name: "language", value: lang)
            ]
        case .discover(let sortBy, let page):
            return [
                URLQueryItem(name: "sort_by", value: sortBy),
                URLQueryItem(name: "page", value: String(page)),
                URLQueryItem(name: "include_adult", value: "false"),
                URLQueryItem(name: "include_video", value: "false"),
                URLQueryItem(name: "language", value: lang)
                
            ]
        case .movieDetail(_, let appendToResponse):
            let value = appendToResponse.joined(separator: ",")
            return [
                URLQueryItem(name: "append_to_response", value: value),
                URLQueryItem(name: "language", value: lang)
            ]
        case .discoverTV(let sortBy, let page):
            return [
                URLQueryItem(name: "sort_by", value: sortBy),
                URLQueryItem(name: "page", value: String(page)),
                URLQueryItem(name: "include_adult", value: "false"),
                URLQueryItem(name: "include_null_first_air_dates", value: "false"),
                URLQueryItem(name: "language", value: lang)
            ]
        case .tvDetail(_, let appendToResponse):
            let value = appendToResponse.joined(separator: ",")
            return [
                URLQueryItem(name: "append_to_response", value: value),
                    URLQueryItem(name: "language", value: lang)

            ]
        case .searchTV(let query, let page):
            return [
                URLQueryItem(name: "query", value: query),
                URLQueryItem(name: "page", value: String(page)),
                URLQueryItem(name: "include_adult", value: "false"),
                URLQueryItem(name: "language", value: lang)
            ]
        case .tvSeasonDetail:
            return [
                URLQueryItem(name: "language", value: lang)
            ]
        case .episodeDetail:
             return [
                 URLQueryItem(name: "language", value: lang),
                 URLQueryItem(name: "append_to_response", value: "images,credits,videos")
             ]
        }
    }
}

class TMDBMovieRepository: MovieRepositoryProtocol {
    private let baseURL = "https://api.themoviedb.org/3"
    private let db = Firestore.firestore()
    // WARNING: In a production app, this key should be secured.
    private let bearerToken = Configuration.tmdbApiKey
    
    private let session: URLSession
    
    init() {
        let config = URLSessionConfiguration.default
        config.urlCache = CacheManager.shared.urlCache
        config.requestCachePolicy = .returnCacheDataElseLoad
        // Increase timeout for slow connections if needed, but default is usually fine
        self.session = URLSession(configuration: config)
    }
    
    // Generic fetch helper
    private func fetch<T: Decodable>(endpoint: TMDBEndpoint) async throws -> T {
        var components = URLComponents(string: baseURL + endpoint.path)
        components?.queryItems = endpoint.queryItems
        
        guard let url = components?.url else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        // Explicitly set policy on request as well to be sure
        request.cachePolicy = .returnCacheDataElseLoad
        
        request.setValue("Bearer \(bearerToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "accept")
        
        let (data, _) = try await session.data(for: request)
        return try JSONDecoder().decode(T.self, from: data)
    }
    
    func fetchNowPlaying() async throws -> [Movie] {
        let response: TMDBResponse<Movie> = try await fetch(endpoint: .nowPlaying)
        return response.results ?? []
    }
    
    func searchMovies(query: String, page: Int = 1) async throws -> [Movie] {
        let response: TMDBResponse<Movie> = try await fetch(endpoint: .search(query: query, page: page))
        return response.results ?? []
    }
    
    func discoverMovies(sortBy: String = "popularity.desc", page: Int = 1) async throws -> [Movie] {
        let response: TMDBResponse<Movie> = try await fetch(endpoint: .discover(sortBy: sortBy, page: page))
        return response.results ?? []
    }
    
    func fetchMovieDetail(id: Int) async throws -> MovieDetail {
        return try await fetch(endpoint: .movieDetail(id: id, appendToResponse: ["videos", "images", "recommendations", "similar", "reviews"]))
    }
    
    func discoverTV(sortBy: String = "popularity.desc", page: Int = 1) async throws -> [TVSeries] {
        let response: TMDBResponse<TVSeries> = try await fetch(endpoint: .discoverTV(sortBy: sortBy, page: page))
        return response.results ?? []
    }
    
    func fetchTVDetail(id: Int) async throws -> TVDetail {
        return try await fetch(endpoint: .tvDetail(id: id, appendToResponse: ["videos", "images", "recommendations", "similar", "reviews"]))
    }
    
    func searchTV(query: String, page: Int = 1) async throws -> [TVSeries] {
        let response: TMDBResponse<TVSeries> = try await fetch(endpoint: .searchTV(query: query, page: page))
        return response.results ?? []
    }
    
    func fetchTVSeasonDetail(tvId: Int, seasonNumber: Int) async throws -> SeasonDetail {
        return try await fetch(endpoint: .tvSeasonDetail(tvId: tvId, seasonNumber: seasonNumber))
    }
    
    func fetchEpisodeDetail(tvId: Int, seasonNumber: Int, episodeNumber: Int) async throws -> EpisodeDetail {
        
        let result: EpisodeDetail = try await fetch(endpoint: .episodeDetail(tvId: tvId, seasonNumber: seasonNumber, episodeNumber: episodeNumber))
        return result
    }
    
    // MARK: - Firestore Integration
    
    func updateMovieUserMeta(_ movie: MovieDetail, for movieId: String) async throws {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        try db.collection("users").document(userId).collection("movies").document(movieId).setData(from: movie, merge: true)
    }
    
    func fetchRemoteMovieDetail(id: String) async throws -> MovieDetail? {
        do {
            guard let userId = Auth.auth().currentUser?.uid else { return nil }
            return try await db.collection("users").document(userId).collection("movies").document(id).getDocument(as: MovieDetail.self)
        } catch {
            return nil
        }
    }
    
    func updateTVUserMeta(_ tv: TVDetail, for tvId: String) async throws {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        try db.collection("users").document(userId).collection("tvseries").document(tvId).setData(from: tv, merge: true)
    }
    
    func fetchRemoteTVDetail(id: String) async throws -> TVDetail? {
        do {
            guard let userId = Auth.auth().currentUser?.uid else { return nil }
            return try await db.collection("users").document(userId).collection("tvseries").document(id).getDocument(as: TVDetail.self)
        } catch {
            return nil
        }
    }
}
