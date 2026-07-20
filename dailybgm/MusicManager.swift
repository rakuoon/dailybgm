import Foundation
import MusicKit
import MediaPlayer
import Combine

class MusicManager: ObservableObject {
    @Published var currentTrack: ApplicationMusicPlayer.Queue.Entry?
    @Published var isPlaying: Bool = false
    
    let player = ApplicationMusicPlayer.shared
    
    // 認証処理
    func requestMusicAuthorization() async -> MusicAuthorization.Status {
        return await MusicAuthorization.request()
    }
    
    // 検索機能
    func searchSongs(with term: String) async throws -> MusicItemCollection<Song> {
        var request = MusicCatalogSearchRequest(term: term,types: [Song.self])
        request.limit = 10
        let response = try await request.response()
        return response.songs
    }
    
    // 再生機能
    func play(track: Track) async throws {
        player.queue = [track]
        try await player.play()
        updateState()
    }
    
    // 状態の更新
    private func updateState() {
        DispatchQueue.main.async {
//            self.isPlaying = self.player.state.isPlaying
            self.currentTrack = self.player.queue.currentEntry
        }
    }

}
