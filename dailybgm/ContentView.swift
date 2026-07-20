import SwiftUI

struct ContentView: View {
    @State private var selection = 1
    @StateObject private var store = MusicRecordStore()

    init() {
        #if os(iOS)
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .white

        let selectedColor = UIColor.black
        let normalColor = UIColor.systemGray3

        // 通常時
        appearance.stackedLayoutAppearance.normal.iconColor = normalColor
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: normalColor
        ]

        // 選択時
        appearance.stackedLayoutAppearance.selected.iconColor = selectedColor
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: selectedColor
        ]

        // iPad / 一部表示モード用にも同じ設定を入れる
        appearance.inlineLayoutAppearance.normal.iconColor = normalColor
        appearance.inlineLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: normalColor
        ]
        appearance.inlineLayoutAppearance.selected.iconColor = selectedColor
        appearance.inlineLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: selectedColor
        ]

        appearance.compactInlineLayoutAppearance.normal.iconColor = normalColor
        appearance.compactInlineLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: normalColor
        ]
        appearance.compactInlineLayoutAppearance.selected.iconColor = selectedColor
        appearance.compactInlineLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: selectedColor
        ]

        UITabBar.appearance().standardAppearance = appearance
        if #available(iOS 15.0, *) {
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }

        // これも入れておくと反映が安定する
        UITabBar.appearance().tintColor = selectedColor
        UITabBar.appearance().unselectedItemTintColor = normalColor
        #endif
    }

    var body: some View {
        TabView(selection: $selection) {
            HomeView(store: store)
                .tabItem {
                    Label("ホーム", systemImage: "house.fill")
                }
                .tag(2)

            CalendarView(store: store)
                .tabItem {
                    Label("カレンダー", systemImage: "calendar")
                }
                .tag(3)

            RankingView(store: store)
                .tabItem {
                    Label("ランキング", systemImage: "trophy.fill")
                }
                .tag(4)
        }
        .onAppear {
            // 念のため表示時にも適用
            let tabBarAppearance = UITabBar.appearance()
            tabBarAppearance.tintColor = .black
            tabBarAppearance.unselectedItemTintColor = .systemGray3
        }
    }
}
