import Foundation

struct MovieUserMeta: Codable, Equatable {
    var watchStatus: WatchStatus = .watchlist
    var userRating: Int = 0
    var watchedMinutes: Int = 0
    var startDate: Date?
    var notes: String = ""
    
    enum WatchStatus: String, Codable, CaseIterable, Identifiable {
        case watchlist = "Watchlist"
        case watching = "Watching"
        case watched = "Watched"
        
        var id: String { rawValue }
    }
}
