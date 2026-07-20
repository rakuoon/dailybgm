import SwiftUI
import Combine
import Foundation

struct MusicRecord: Identifiable, Codable {
    let id = UUID()
    var title: String
    var artist: String
    var album: String
    var genre: String
    var date: Date = Date()
    var imageURL: URL? = nil
}

class MusicRecordStore: ObservableObject {
    @Published var records: [MusicRecord] = [] {
        didSet {
            save()
        }
    }

    init() {
        load()
    }

    func add(_ record: MusicRecord) {
        records.append(record)
    }


    // MARK: - 統計

    /// 総曲数
    var totalSongs: Int {
        records.count
    }


    /// 登録したアーティスト数
    var artistCount: Int {
        Set(records.map { $0.artist }).count
    }


    /// 連続記録日数
    var streakDays: Int {

        guard !records.isEmpty else {
            return 0
        }

        let calendar = Calendar.current

        let days = Set(
            records.map {
                calendar.startOfDay(for: $0.date)
            }
        )

        var streak = 0
        var current = calendar.startOfDay(for: Date())

        while days.contains(current) {

            streak += 1

            guard let previous = calendar.date(
                byAdding: .day,
                value: -1,
                to: current
            ) else {
                break
            }

            current = previous
        }

        return streak
    }


    private func save() {
        if let encoded = try? JSONEncoder().encode(records) {
            UserDefaults.standard.set(
                encoded,
                forKey: "musicRecords"
            )
        }
    }


    private func load() {
        if let data = UserDefaults.standard.data(
            forKey: "musicRecords"
        ),
        let decoded = try? JSONDecoder().decode(
            [MusicRecord].self,
            from: data
        ) {
            records = decoded
        }
    }
}
