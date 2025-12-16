import Foundation

struct TVUserMeta: Codable, Equatable {
    var watchStatus: WatchStatus = .watchlist
    var userRating: Int = 0
    var notes: String = ""
    
    // Key: Season Number (String key for Firestore compatibility), Value: Array of Watched Episode Numbers
    var watchedEpisodes: [String: [Int]] = [:]
    
    enum WatchStatus: String, Codable, CaseIterable, Identifiable {
        case watchlist = "Watchlist"
        case watching = "Watching"
        case watched = "Watched"
        
        var id: String { rawValue }
    }
}
