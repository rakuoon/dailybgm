import Foundation
import MusicKit

protocol MusicService {
    func fetchSongs() async throws -> MusicItemCollection<Song>
    func fetchAndPrintRecentlyPlayed() async throws -> MusicItemCollection<Song>
}

class MusicServiceImpl: MusicService {
    
    func fetchSongs() async throws -> MusicItemCollection<Song> {
        do {
            let response = try await MusicLibraryRequest<Song>().response()
            return response.items
        } catch {
//            handleError(error, context: "Fetching songs failed")
            throw error
        }
    }
    
    
    func fetchAndPrintRecentlyPlayed() async throws -> MusicItemCollection<Song> {
        let status = await MusicAuthorization.request()
        guard status == .authorized else {
            throw NSError(
                domain: "AppleMusicAuth",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Apple Musicへのアクセスが許可されていません。"]
            )
        }

        var request = MusicRecentlyPlayedRequest<Song>()
        request.limit = 25
        request.offset = 0

        let response = try await request.response()
        return response.items
    }
}

