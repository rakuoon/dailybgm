import Foundation
import MusicKit
import Combine

@MainActor
class MusicViewModel: ObservableObject {

    @Published var songs: [Song] = []

    func authorize() async {
        let status = await MusicAuthorization.request()
        print("MusicKit認証:", status)
    }


    func searchSongs(term: String) async {

        print("検索:", term)

        guard !term.isEmpty else {
            songs = []
            return
        }

        do {
            var request = MusicCatalogSearchRequest(
                term: term,
                types: [Song.self]
            )

            request.limit = 20

            let response = try await request.response()

            print("件数:", response.songs.count)

            songs = Array(response.songs)

        } catch {

            print("検索エラー:", error)

            songs = []
        }
    }
}
