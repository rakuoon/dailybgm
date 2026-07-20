import SwiftUI
import MusicKit

struct SheetView: View {

    @ObservedObject var store: MusicRecordStore
    @StateObject private var viewModel = MusicViewModel()

    @State private var searchText = ""

    @Environment(\.dismiss) private var dismiss

    var displayedSongs: [Song] {
        viewModel.songs
    }

    var body: some View {
        NavigationStack {
            List(displayedSongs, id: \.id) { song in
                
                HStack(spacing: 12) {
                    
                    AsyncImage(url: song.artwork?.url(width: 100, height: 100)) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        ProgressView()
                    }
                    .frame(width: 55, height: 55)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(song.title)
                            .font(.headline)
                        
                        Text(song.artistName)
                            .font(.subheadline)
                            .foregroundStyle(.gray)
                    }
                    
                    Spacer()
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    
                    let record = MusicRecord(
                        title: song.title,
                        artist: song.artistName,
                        album: song.albumTitle ?? "",
                        genre: song.genreNames.first ?? "未分類",
                        imageURL: song.artwork?.url(width: 500, height: 500)
                    )
                    
                    store.add(record)
                    dismiss()
                }
                
            }
            .navigationTitle("曲を追加")
            
            .searchable(text: $searchText, prompt: "曲名・アーティスト")
            
            .onChange(of: searchText) { newValue in

                print("入力:", newValue)

                Task {
                    await viewModel.searchSongs(term: newValue)
                }
            }
            .onAppear {
                Task {
                    await viewModel.authorize()
                }
            }
        }
    }
}
