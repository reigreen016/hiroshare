import SwiftUI

struct HomeView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        let t = store.t
        let me = store.me
        let isDriver = me.role == .driver
        NavigationStack {
            List {
                ScreenHeader(title: "hiroshare", brand: true)

                Section {
                    PlantCard(kg: store.monthlyKg(me.id))
                } footer: {
                    Text(t("estimate"))
                }
                .listRowBackground(Theme.hero)

                Section(t("home.next")) {
                    if let trip = store.nextTrip {
                        NavigationLink(value: trip.id) { TripCard(trip: trip) }
                    } else {
                        Text(t(isDriver ? "home.none.driver" : "home.none.passenger"))
                            .foregroundStyle(.secondary)
                    }
                }
                .listRowBackground(Theme.card)

                Section {
                    Button {
                        store.tab = .rides
                    } label: {
                        // Plain HStack: inside a List, Label adds an icon column that pushes the text off-centre.
                        HStack(spacing: 6) {
                            Image(systemName: isDriver ? "plus" : "magnifyingglass")
                            Text(t(isDriver ? "home.create" : "home.find"))
                        }
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                } footer: {
                    Text(t.f("home.demoBanner", me.name(store.language) + " · " + t(isDriver ? "role.driver" : "role.passenger")))
                }
            }
            .themedList()
            .navigationTitle("hiroshare")
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { TripDetailView(tripID: $0) }
        }
    }
}
