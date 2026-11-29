import SwiftUI

// MARK: - My trips

struct MyTripsView: View {
    @Environment(AppStore.self) private var store
    @State private var showPast = false

    var body: some View {
        let t = store.t
        let list = store.myTrips
            .filter { showPast ? $0.completedAt != nil : $0.completedAt == nil }
            .sorted { showPast ? $0.departure > $1.departure : $0.departure < $1.departure }
        NavigationStack {
            List {
                ScreenHeader(title: t("trips.title"))
                Section {
                    Picker(t("trips.title"), selection: $showPast) {
                        Text(t("trips.upcoming")).tag(false)
                        Text(t("trips.past")).tag(true)
                    }
                    .pickerStyle(.segmented)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
                if list.isEmpty {
                    ContentUnavailableView(t("trips.empty"), systemImage: "car.side")
                } else {
                    Section {
                        ForEach(list) { trip in
                            let driving = trip.driverID == store.me.id
                            NavigationLink(value: trip.id) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Label(t(driving ? "trips.driving" : "trips.riding"),
                                          systemImage: driving ? "steeringwheel" : "figure.seated.seatbelt")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(.secondary)
                                    TripCard(trip: trip)
                                }
                            }
                        }
                    }
                    .listRowBackground(Theme.card)
                }
            }
            .themedList()
            .navigationTitle(t("trips.title"))
            .navigationDestination(for: UUID.self) { TripDetailView(tripID: $0) }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

// MARK: - Leaderboard

struct CommunityView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        let t = store.t
        let lang = store.language
        let board = store.leaderboard
        let myRank = (board.firstIndex { $0.id == store.me.id } ?? 0) + 1
        NavigationStack {
            List {
                ScreenHeader(title: t("community.title"))
                Section {
                    ForEach(Array(board.enumerated()), id: \.element.id) { index, account in
                        let kg = store.monthlyKg(account.id)
                        let isMe = account.id == store.me.id
                        HStack(spacing: 12) {
                            Group {
                                if index == 0 {
                                    Image(systemName: "trophy.fill").foregroundStyle(.yellow)
                                } else {
                                    Text(String(format: "%02d", index + 1))
                                        .monospacedDigit()
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .frame(width: 28)
                            Avatar(account: account, size: 40)
                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 6) {
                                    Text(account.name(lang)).font(.headline)
                                    if isMe {
                                        Text(t("community.you"))
                                            .font(.caption2.weight(.bold))
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .foregroundStyle(.green)
                                            .background(Color.green.opacity(0.15), in: Capsule())
                                    }
                                }
                                Text(account.affiliation(lang)).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            PlantView(stage: AppStore.plantStage(kg))
                                .frame(width: 30, height: 30)
                            Text(String(format: "%.1f kg", kg))
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.green)
                                .monospacedDigit()
                        }
                        .listRowBackground(isMe ? Color.green.opacity(0.08) : nil)
                    }
                } header: {
                    Text(t.f("community.header", monthName(store.now, lang)))
                } footer: {
                    Text(t("community.sample"))
                }
                .listRowBackground(Theme.card)

                Section {
                    Label(t.f("community.rank", myRank), systemImage: "sparkles")
                }

                .listRowBackground(Theme.card)
            }
            .themedList()
            .navigationTitle(t("community.title"))
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

// MARK: - Completion (shown to driver and passengers)

struct CompletionView: View {
    let celebration: Celebration
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let t = store.t
        NavigationStack {
            Group {
                if let trip = store.trips.first(where: { $0.id == celebration.tripID }) {
                    let booking = celebration.isDriver ? nil : trip.booking(for: store.me.id)
                    let stage = AppStore.plantStage(store.monthlyKg(store.me.id))
                    List {
                        Section {
                            VStack(spacing: 10) {
                                PlantView(stage: stage)
                                    .frame(width: 130, height: 130)
                                Text(t("complete.title")).font(.title.weight(.bold))
                                Text(t.f("complete.grew", t("plant.stage\(stage)")))
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                        }
                        .listRowBackground(Theme.card)
                        Section(t("complete.saved")) {
                            CO2Breakdown(trip: trip, booking: booking)
                        }
                        .listRowBackground(Theme.card)
                        if booking != nil {
                            Section {
                                Label(t.f("complete.thanks", trip.gift.item), systemImage: trip.gift.kind.symbol)
                            }
                            .listRowBackground(Theme.card)
                        }
                    }
                    .themedList()
                } else {
                    ContentUnavailableView(t("detail.gone"), systemImage: "car.side")
                }
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(t("complete.done")) { dismiss() }
                }
            }
        }
        .onDisappear {
            if !celebration.isDriver { store.markSeen(celebration.tripID) }
        }
    }
}
