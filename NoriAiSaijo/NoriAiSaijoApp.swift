import SwiftUI

@main
struct NoriAiSaijoApp: App {
    @State private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
        }
    }
}

struct ContentView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        @Bindable var store = store
        let t = store.t
        let isDriver = store.me.role == .driver

        TabView(selection: $store.tab) {
            HomeView()
                .tabItem { Label(t("tab.home"), systemImage: "house") }
                .tag(AppTab.home)
            Group {
                if isDriver { CreateRideView() } else { FindRidesView() }
            }
            .tabItem {
                isDriver
                    ? Label(t("tab.create"), systemImage: "plus.circle")
                    : Label(t("tab.find"), systemImage: "magnifyingglass")
            }
            .tag(AppTab.rides)
            MyTripsView()
                .tabItem { Label(t("tab.trips"), systemImage: "list.bullet.rectangle") }
                .tag(AppTab.trips)
            CommunityView()
                .tabItem { Label(t("tab.community"), systemImage: "trophy") }
                .tag(AppTab.community)
        }
        .id(store.currentAccountID)
        .environment(\.locale, store.language.locale)
        .sheet(item: $store.celebration) { c in
            CompletionView(celebration: c)
                .environment(\.locale, store.language.locale)
        }
        .overlay(alignment: .top) {
            if let text = store.toast {
                ToastView(text: text)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .padding(.top, 4)
            }
        }
        .animation(.spring(duration: 0.35), value: store.toast)
        .task(id: store.currentAccountID) { store.checkCelebration() }
    }
}
