import Foundation
import ConfidentialKit

enum Configuration {
    enum Error: Swift.Error {
        case missingKey, invalidValue
    }

    static func value<T>(for key: String) throws -> T where T: LosslessStringConvertible {
        guard let object = Bundle.main.object(forInfoDictionaryKey: key) else {
            throw Error.missingKey
        }

        switch object {
        case let value as T:
            return value
        case let string as String:
            guard let value = T(string) else { fallthrough }
            return value
        default:
            throw Error.invalidValue
        }
    }
    
    static var tmdbApiKey: String {
        // Fallback or crash if missing? For this app, we'll try to fetch or return empty safely
        // But typically we should crash if config is missing.
        // For development, we'll use try? to avoid crashing preview if not set up, but log it.
        return Secrets.$apiKey
        
    }
    
    static var googleApiKey: String {
        return Secrets.$googleApi
    }
    
    static var imageBaseURL: String {
        // Note: https is usually stripped by xcconfig parsing if not careful with slashes,
        // so we use simple variable or handle it.
        // In xcconfig: https:/$()/image.tmdb.org/t/p/ is a trick to keep double slashes.
        // We will fallback to a default if missing.
        do {
            return try value(for: "TMDB_IMAGE_BASE_URL")
        } catch {
            return "https://image.tmdb.org/t/p/"
        }
    }
    
    static var posterSize: String {
        do {
            return try value(for: "TMDB_IMAGE_SIZE_POSTER")
        } catch {
            return "w500"
        }
    }
    
    static var backdropSize: String {
        do {
            return try value(for: "TMDB_IMAGE_SIZE_BACKDROP")
        } catch {
            return "w780"
        }
    }
}
