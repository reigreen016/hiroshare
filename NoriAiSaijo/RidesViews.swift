import SwiftUI

// MARK: - Passenger: find a ride

struct FindRidesView: View {
    @Environment(AppStore.self) private var store
    @State private var direction: Direction = .toCampus

    var body: some View {
        let t = store.t
        let list = store.trips
            .filter { $0.direction == direction && $0.completedAt == nil && $0.departure > store.now && $0.driverID != store.me.id }
            .sorted { $0.departure < $1.departure }
        NavigationStack {
            List {
                ScreenHeader(title: t("find.title"))
                Section {
                    StopsMap(stops: direction.stops, lang: store.language)
                        .frame(height: 200)
                        .listRowInsets(EdgeInsets())
                }
                .listRowBackground(Theme.card)
                Section {
                    Picker(t("create.direction"), selection: $direction) {
                        ForEach(Direction.allCases) { Text(t("dir.\($0.rawValue)")).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
                if list.isEmpty {
                    ContentUnavailableView(t("find.empty"), systemImage: "car.side",
                                           description: Text(t("find.emptyHint")))
                } else {
                    Section {
                        ForEach(list) { trip in
                            NavigationLink(value: trip.id) { TripCard(trip: trip) }
                        }
                    }
                    .listRowBackground(Theme.card)
                }
            }
            .themedList()
            .navigationTitle(t("find.title"))
            .navigationDestination(for: UUID.self) { TripDetailView(tripID: $0) }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

// MARK: - Driver: register a ride

struct CreateRideView: View {
    @Environment(AppStore.self) private var store
    @State private var direction: Direction = .toCampus
    @State private var selected: Set<String> = Set(Corridor.stops.map(\.id))
    @State private var departure = CreateRideView.defaultDeparture()
    @State private var arrival = CreateRideView.defaultDeparture().addingTimeInterval(20 * 60)
    @State private var seats = 3
    @State private var giftKind: GiftKind = .snack
    @State private var giftItem = "Pocky"
    @State private var error: String?

    static func defaultDeparture() -> Date {
        let target = Date().addingTimeInterval(45 * 60)
        return Date(timeIntervalSinceReferenceDate: (target.timeIntervalSinceReferenceDate / 300).rounded(.up) * 300)
    }

    private var orderedIDs: [String] {
        direction.stops.map(\.id).filter { selected.contains($0) }
    }

    private var draft: Trip {
        Trip(driverID: store.me.id, direction: direction, stopIDs: orderedIDs,
             departure: departure, arrival: arrival, seats: seats,
             gift: Gift(kind: giftKind, item: giftItem.trimmingCharacters(in: .whitespaces)))
    }

    var body: some View {
        let t = store.t
        let lang = store.language
        let preview = draft
        NavigationStack {
            Form {
                ScreenHeader(title: t("create.title"))
                Section {
                    StopsMap(stops: preview.stops.count >= 2 ? preview.stops : direction.stops, lang: lang)
                        .frame(height: 180)
                        .listRowInsets(EdgeInsets())
                }
                .listRowBackground(Theme.card)

                Section(t("create.direction")) {
                    Picker(t("create.direction"), selection: $direction) {
                        ForEach(Direction.allCases) { Text(t("dir.\($0.rawValue)")).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }

                .listRowBackground(Theme.card)

                Section {
                    ForEach(direction.stops) { stop in
                        Toggle(isOn: binding(stop.id)) {
                            HStack {
                                Text(stop.name(lang))
                                Spacer()
                                if selected.contains(stop.id) && preview.stopIDs.count >= 2 {
                                    Text(hm(preview.time(at: stop.id)))
                                        .monospacedDigit()
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                } header: {
                    Text(t("create.stops"))
                } footer: {
                    Text(t("create.stopsFoot"))
                }

                .listRowBackground(Theme.card)

                Section {
                    DatePicker(t("create.departure"), selection: $departure, in: Date()...,
                               displayedComponents: [.date, .hourAndMinute])
                    DatePicker(t("create.arrival"), selection: $arrival, in: departure...,
                               displayedComponents: [.hourAndMinute])
                    Button(t("create.suggest")) {
                        let minutes = max(5, (preview.totalKm / 25 * 60).rounded())
                        arrival = departure.addingTimeInterval(minutes * 60)
                    }
                } header: {
                    Text(t("create.times"))
                } footer: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(t.f("create.deadline", hm(departure.addingTimeInterval(-600))))
                        if departure.timeIntervalSinceNow < 30 * 60 {
                            Text(t("create.early")).foregroundStyle(.orange)
                        }
                    }
                }

                .listRowBackground(Theme.card)

                Section {
                    Stepper(t.f("create.seats", seats), value: $seats, in: 1...6)
                }

                .listRowBackground(Theme.card)

                Section {
                    Picker(t("create.giftKind"), selection: $giftKind) {
                        ForEach(GiftKind.allCases) { kind in
                            Label(t("gift.\(kind.rawValue)"), systemImage: kind.symbol).tag(kind)
                        }
                    }
                    TextField(t("create.giftItem"), text: $giftItem)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(giftKind.presets, id: \.self) { item in
                                Button(item) { giftItem = item }
                                    .buttonStyle(.bordered)
                                    .controlSize(.small)
                            }
                        }
                    }
                } header: {
                    Text(t("create.gift"))
                } footer: {
                    Text(t("detail.giftFoot"))
                }

                .listRowBackground(Theme.card)

                Section {
                    Button(action: submit) {
                        Text(t("create.submit"))
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                } footer: {
                    if let error {
                        Text(error).foregroundStyle(.red)
                    }
                }
            }
            .themedList()
            .navigationTitle(t("create.title"))
            .toolbar(.hidden, for: .navigationBar)
            .onChange(of: departure) { oldValue, newValue in
                arrival = arrival.addingTimeInterval(newValue.timeIntervalSince(oldValue))
            }
            .onChange(of: giftKind) {
                giftItem = giftKind.presets.first ?? ""
            }
        }
    }

    private func binding(_ id: String) -> Binding<Bool> {
        Binding(
            get: { selected.contains(id) },
            set: { on in
                if on { selected.insert(id) } else { selected.remove(id) }
            }
        )
    }

    private func submit() {
        let t = store.t
        guard orderedIDs.count >= 2 else { error = t("create.invalid.stops"); return }
        guard arrival > departure else { error = t("create.invalid.time"); return }
        guard departure.addingTimeInterval(-600) > Date() else { error = t("create.invalid.past"); return }
        error = nil
        store.createTrip(draft)
        departure = Self.defaultDeparture()
    }
}
