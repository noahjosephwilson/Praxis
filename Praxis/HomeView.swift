import SwiftUI

struct HomeView: View {
    @State private var selected: Tab = .home
    enum Tab: Hashable { case home, maps, record, groups, you }

    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .white
        let layout = appearance.stackedLayoutAppearance
        layout.normal.iconColor = .black
        layout.normal.titleTextAttributes = [.foregroundColor: UIColor.black]
        appearance.inlineLayoutAppearance = layout
        appearance.compactInlineLayoutAppearance = layout
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
        UITabBar.appearance().unselectedItemTintColor = .black
    }

    var body: some View {
        TabView(selection: $selected) {
            // ⬇️ Home tab gets its own NavigationStack so it can show a navbar
            NavigationStack { HomeFeedPage() }
                .tabItem { Label("Home", systemImage: "house") }
                .badge(6)
                .tag(Tab.home)

            MapsPage()
                .tabItem { Label("Maps", systemImage: "map") }
                .tag(Tab.maps)

            RecordPage()
                .tabItem { Label("Record", systemImage: "record.circle") }
                .tag(Tab.record)

            GroupsPage()
                .tabItem { Label("Groups", systemImage: "person.3") }
                .tag(Tab.groups)

            // You tab already has its own NavigationStack elsewhere
            NavigationStack { ProfilePage() }
                .tabItem { Label("You", systemImage: "person.crop.circle") }
                .tag(Tab.you)
        }
        .tint(.orange)
    }
}

