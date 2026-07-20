import SwiftUI

struct CalendarView: View {

    @ObservedObject var store: MusicRecordStore
    @State private var currentDate = Date()

    let columns = Array(repeating: GridItem(.flexible()), count: 7)
    let weekdays = ["日", "月", "火", "水", "木", "金", "土"]

    var daysInMonth: [Date?] {
        let calendar = Calendar.current

        guard let startOfMonth = calendar.date(
            from: calendar.dateComponents([.year, .month], from: currentDate)
        ) else {
            return []
        }

        let firstWeekday = calendar.component(.weekday, from: startOfMonth) - 1
        let range = calendar.range(of: .day, in: .month, for: startOfMonth)!

        var days: [Date?] = Array(repeating: nil, count: firstWeekday)

        for day in range {
            let date = calendar.date(byAdding: .day, value: day - 1, to: startOfMonth)
            days.append(date)
        }

        return days
    }

    func recordForDate(_ date: Date) -> MusicRecord? {
        let calendar = Calendar.current

        let recordsOnThatDay = store.records.filter {
            calendar.isDate($0.date, inSameDayAs: date)
        }

        if let recordWithImage = recordsOnThatDay.first(where: { $0.imageURL != nil }) {
            return recordWithImage
        }

        return nil
    }

    func changeMonth(by value: Int) {
        withAnimation(.easeInOut(duration: 0.25)) {
            currentDate = Calendar.current.date(byAdding: .month, value: value, to: currentDate)!
        }
    }

    var body: some View {
        VStack {
            HStack {
                Button("<") {
                    changeMonth(by: -1)
                }
                .foregroundStyle(.gray)

                Spacer()

                Text(
                    currentDate.formatted(
                        Date.FormatStyle()
                            .locale(Locale(identifier: "ja_JP"))
                            .year(.defaultDigits)
                            .month(.wide)
                    )
                )
                .font(.title2)
                .foregroundStyle(.black)

                Spacer()

                Button(">") {
                    changeMonth(by: 1)
                }
                .foregroundStyle(.gray)
            }
            .padding()

            LazyVGrid(columns: columns) {
                ForEach(weekdays, id: \.self) { day in
                    Text(day)
                        .font(.caption)
                        .foregroundStyle(.gray)
                }
            }

            let monthDays = daysInMonth

            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(monthDays.indices, id: \.self) { index in
                    if let date = monthDays[index] {
                        let record = recordForDate(date)
                        let day = Calendar.current.component(.day, from: date)

                        ZStack {
                            if let url = record?.imageURL {
                                AsyncImage(url: url) { phase in
                                    switch phase {
                                    case .empty:
                                        Color.gray.opacity(0.2)

                                    case .success(let image):
                                        image
                                            .resizable()
                                            .scaledToFill()

                                    case .failure:
                                        Color.gray.opacity(0.2)
                                            .overlay {
                                                Image(systemName: "photo")
                                                    .foregroundStyle(.gray)
                                            }

                                    @unknown default:
                                        Color.gray.opacity(0.2)
                                    }
                                }
                            } else {
                                Color.gray.opacity(0.1)
                            }

                            VStack {
                                Spacer()
                                Text("\(day)")
                                    .font(.system(size: 10))
                                    .foregroundStyle(.black)
                                    .frame(height: 20)
                            }
                        }
                        .frame(width: 50, height: 50)
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .onAppear {
                            let currentRecord = recordForDate(date)
                            print("onAppear date:", date)
                            print("onAppear record:", currentRecord as Any)
                            print("onAppear imageURL:", currentRecord?.imageURL as Any)
                        }

                    } else {
                        Color.clear
                            .frame(width: 50, height: 50)
                    }
                }
            }
            .padding(.horizontal)

            Spacer()
        }
        .contentShape(Rectangle())
        .gesture(
            DragGesture()
                .onEnded { value in
                    let horizontalAmount = value.translation.width
                    let verticalAmount = value.translation.height

                    // 縦方向の動きが強いときは無視
                    guard abs(horizontalAmount) > abs(verticalAmount) else { return }

                    if horizontalAmount < -50 {
                        // 左スワイプ → 次の月
                        changeMonth(by: 1)
                    } else if horizontalAmount > 50 {
                        // 右スワイプ → 前の月
                        changeMonth(by: -1)
                    }
                }
        )
        .onAppear {
            print("===== store.records 全件 =====")
            for record in store.records {
                print("title:", record.title)
                print("date:", record.date)
                print("imageURL:", record.imageURL as Any)
                print("------------------")
            }
        }
    }
}

#Preview {
    CalendarView(store: MusicRecordStore())
}
