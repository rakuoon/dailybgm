import SwiftUI

struct RankingView: View {
    @ObservedObject var store: MusicRecordStore
    @State private var selectedPeriod: Period = .thisMonth
    
    enum Period: String, CaseIterable {
        case thisMonth = "今月"
        case thisYear = "今年"
        case allTime = "全期間"
    }
    
    var filteredRecords: [MusicRecord] {
        let calendar = Calendar.current
        let now = Date()
        return store.records.filter { record in
            switch selectedPeriod {
            case .thisMonth:
                return calendar.isDate(record.date, equalTo: now, toGranularity: .month)
            case .thisYear:
                return calendar.isDate(record.date, equalTo: now, toGranularity: .year)
            case .allTime:
                return true
            }
        }
        .prefix(10)
        .map { $0 }
    }
    
    var body: some View {
        VStack {
            Picker("期間", selection: $selectedPeriod) {
                ForEach(Period.allCases, id: \.self) { period in
                    Text(period.rawValue)
                }
            }
            .pickerStyle(.segmented)
            .padding()
            
            List {
                ForEach(0..<10, id: \.self) { index in
                    HStack(spacing: 12) {
                        Text("\(index + 1)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .frame(width: 30)
                        
                        if index < filteredRecords.count {
                            let record = filteredRecords[index]
                            // ジャケ写
                            ZStack {
                                if let url = record.imageURL {
                                    AsyncImage(url: url) { image in
                                        image
                                            .resizable()
                                            .scaledToFill()
                                    } placeholder: {
                                        Color.gray.opacity(0.3)
                                    }
                                } else {
                                    Color.gray.opacity(0.3)
                                    Image(systemName: "music.note")
                                        .foregroundStyle(.white)
                                }
                            }
                            .frame(width: 60, height: 60)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            
                            VStack(alignment: .leading) {
                                Text(record.title)
                                    .font(.headline)
                                Text(record.artist)
                                    .font(.subheadline)
                                    .foregroundStyle(.gray)
                                Text(record.genre)
                                    .font(.caption)
                                    .foregroundStyle(.gray)
                            }
                            
                            Spacer()
                            
                            Text(record.date.formatted(Date.FormatStyle()
                                .locale(Locale(identifier: "ja_JP"))
                                .month(.defaultDigits)
                                .day(.defaultDigits)
                            ))
                            .font(.caption)
                            .foregroundStyle(.gray)
                            
                        } else {
                            // データなし
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 60, height: 60)
                                .cornerRadius(8)
                            
                            Text("-")
                                .foregroundStyle(.gray)
                            
                            Spacer()
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }
}

#Preview {
    RankingView(store: MusicRecordStore())
}
