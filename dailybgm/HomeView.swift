import SwiftUI
import MusicKit

struct HomeView: View {
    @State private var showSheet = false
    @State private var isRotating = false
    @StateObject private var viewModel = MusicViewModel()
    @State private var showToast = false
    @ObservedObject var store: MusicRecordStore
    var body: some View {
        ZStack(alignment: .top) {
            ScrollView {
                VStack(alignment: .center) {
                    
                    // ヘッダー
                    HStack {
                        Image(systemName: "opticaldisc")
                            .resizable()
                            .frame(width: 70, height: 70)
                            .rotationEffect(.degrees(isRotating ? 360 : 0))
                            .animation(
                                Animation.linear(duration: 10.0)
                                    .repeatForever(autoreverses: false),
                                value: isRotating
                            )
                            .onAppear {
                                isRotating = true
                            }

                        Spacer()

                        VStack(alignment: .center, spacing: 4) {
                            Text("TODAY")
                                .foregroundStyle(.gray)
                            Text("今日の一曲を記録しよう")
                        }

                        Spacer()

                        Button("+") {
                            showSheet = true
                        }
                        .font(.system(size: 40))
                        .foregroundStyle(.black)
                        .frame(width: 50, height: 50)
                        .background(.yellow)
                        .clipShape(Circle())
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(.gray.opacity(0.6))
                    .cornerRadius(30)
                    .padding(.horizontal)
                    .padding(.top, 12)
                    
                    Button("テスト追加") {
                        store.add(
                            MusicRecord(
                                title: "テスト曲",
                                artist: "テストアーティスト",
                                album: "テストアルバム",
                                genre: "ポップ"
                            )
                        )
                    }
                    
                    // 統計
                    HStack {
                        VStack {
                            Image(systemName: "flame")
                            Text("\(store.streakDays)日")
                            Text("連続記録")
                        }
                        .font(.body)
                        .frame(maxWidth: .infinity)
                        .frame(height: 100)
                        .background(.gray.opacity(0.6))
                        .cornerRadius(25)
                        
                        VStack {
                            Image(systemName: "music.note")
                            Text("\(store.totalSongs)曲")
                            Text("総曲数")
                        }
                        .font(.body)
                        .frame(maxWidth: .infinity)
                        .frame(height: 100)
                        .background(.gray.opacity(0.6))
                        .cornerRadius(25)
                        
                        VStack {
                            Image(systemName: "person")
                            Text("\(store.artistCount)人")
                            Text("アーティスト")
                        }
                        .font(.body)
                        .frame(maxWidth: .infinity)
                        .frame(height: 100)
                        .background(.gray.opacity(0.6))
                        .cornerRadius(25)
                    }
                    .padding()
                    
                    
                    ForEach(store.records) { record in
                        MusicRecordCardView(record: record)
                    }
                    
                    // ミュージックカードリスト
//                    ForEach(store.records) { record in
//                        VStack(alignment: .leading) {
//                            Text(record.date.formatted(Date.FormatStyle()
//                                .locale(Locale(identifier: "ja_JP"))
//                                .month(.defaultDigits)
//                                .day(.defaultDigits)
//                                .weekday(.short)
//                            ))
//                            .font(.system(size: 20))
//                            .foregroundStyle(.gray)
//                            .padding()
//                            
//                            HStack(alignment: .top, spacing: 10) {
//                                AsyncImage(url: record.imageURL) { image in
//                                    image
//                                        .resizable()
//                                        .scaledToFill()
//                                } placeholder: {
//                                    Color.gray.opacity(0.3)
//                                }
//                                .frame(width: 60, height: 60)
//                                .clipShape(RoundedRectangle(cornerRadius: 8))
//                                .frame(width: 135, height: 135)
//                                .background(.black)
//                                .cornerRadius(25)
//                                .padding(.horizontal)
//                                VStack {
//                                    Text(record.title)
//                                        .font(.system(size: 35))
//                                    Text(record.artist)
//                                        .font(.system(size: 20))
//                                    HStack {
//                                        Text(record.genre)
//                                            .font(.caption)
//                                    }
//                                }
//                                Spacer()
//                            }
//                        }
//                        .frame(height: 220)
//                        .frame(maxWidth: .infinity)
//                        .background(.gray.opacity(0.6))
//                        .cornerRadius(25)
//                        .padding(.horizontal)
//                    }
                    
                }
            }
            .sheet(isPresented: $showSheet) {
                SheetView(store: store)
            }
            .onChange(of: showSheet) { isShowing in   // ← ScrollViewに移動
                if !isShowing && !store.records.isEmpty {
                    showToast = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        showToast = false
                    }
                }
            }
            .onAppear {
                Task {
                    await viewModel.authorize()
                }
            }
            
            // トースト
            if showToast {
                Text("保存しました！")
                    .padding()
                    .background(.black.opacity(0.8))
                    .foregroundStyle(.white)
                    .cornerRadius(10)
                    .padding(.top, 20)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .animation(.easeInOut, value: showToast)
            }
        }
    }
}

#Preview {
    HomeView(store: MusicRecordStore())
}
