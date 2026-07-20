import SwiftUI

struct MusicRecordCardView: View {
    let record: MusicRecord
    @State private var isFlipped = false

    var body: some View {
        Group {
            if isFlipped {
                backView
                    .onTapGesture {
                        isFlipped.toggle()
                    }
            } else {
                frontView
                    .onTapGesture {
                        isFlipped.toggle()
                    }
            }
        }
        .frame(height: 220)
        .frame(maxWidth: .infinity)
        .background(.gray.opacity(0.6))
        .cornerRadius(25)
        .padding(.horizontal)
    }

    // 表面
    private var frontView: some View {
        VStack(alignment: .leading) {
            Text(record.date.formatted(
                Date.FormatStyle()
                    .locale(Locale(identifier: "ja_JP"))
                    .month(.defaultDigits)
                    .day(.defaultDigits)
                    .weekday(.short)
            ))
            .font(.system(size: 20))
            .foregroundStyle(.gray)
            .padding()

            HStack(alignment: .top, spacing: 10) {
                AsyncImage(url: record.imageURL) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Color.gray.opacity(0.3)
                }
                .frame(width: 60, height: 60)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .frame(width: 135, height: 135)
                .background(.black)
                .cornerRadius(25)
                .padding(.horizontal)

                VStack(alignment: .leading, spacing: 8) {
                    Text(record.title)
                        .font(.system(size: 28, weight: .bold))
                        .lineLimit(2)

                    Text(record.artist)
                        .font(.system(size: 18))
                        .foregroundStyle(.secondary)

                    Text(record.genre)
                        .font(.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.black.opacity(0.1))
                        .clipShape(Capsule())
                }

                Spacer()
            }
        }
    }

    // 裏面
    private var backView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("曲名: \(record.title)")
            Text("アーティスト: \(record.artist)")
            Text("アルバム: \(record.album.isEmpty ? "未設定" : record.album)")
            Text("ジャンル: \(record.genre)")
            Text("記録日: \(record.date.formatted(date: .long, time: .shortened))")
            Spacer()
        }
    }
}
