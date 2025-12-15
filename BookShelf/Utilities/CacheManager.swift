import Foundation

class CacheManager {
    static let shared = CacheManager()
    
    let urlCache: URLCache
    
    private init() {
        // 50 MB Memory Cache
        let memoryCapacity = 50 * 1024 * 1024
        // 200 MB Disk Cache
        let diskCapacity = 200 * 1024 * 1024
        
        urlCache = URLCache(
            memoryCapacity: memoryCapacity,
            diskCapacity: diskCapacity,
            diskPath: "tmdb_cache"
        )
    }
    
    func clearCache() {
        urlCache.removeAllCachedResponses()
    }
}
