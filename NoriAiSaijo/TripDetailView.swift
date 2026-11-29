import SwiftUI

struct TripDetailView: View {
    let tripID: UUID
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var pickup = ""
    @State private var dropoff = ""
    @State private var confirmCancelBooking = false
    @State private var confirmCancelTrip = false

    var body: some View {
        if let trip = store.trips.first(where: { $0.id == tripID }) {
            content(trip)
        } else {
            ContentUnavailableView(store.t("detail.gone"), systemImage: "car.side")
        }
    }

    private func stopsAfter(_ id: String, in trip: Trip) -> [Stop] {
        guard let i = trip.stopIDs.firstIndex(of: id), i + 1 < trip.stopIDs.count else { return [] }
        return Array(trip.stops[(i + 1)...])
    }

    @ViewBuilder
    private func content(_ trip: Trip) -> some View {
        let t = store.t
        let lang = store.language
        let me = store.me
        let state = trip.state(at: store.now)
        let isDriver = trip.driverID == me.id
        let myBooking = trip.booking(for: me.id)
        let canBook = !isDriver && myBooking == nil && state == .open && me.role == .passenger
        let driver = store.account(trip.driverID)
        let pick: String? = myBooking?.pickup ?? (canBook ? pickup : nil)
        let drop: String? = myBooking?.dropoff ?? (canBook ? dropoff : nil)

        List {
            Section {
                StopsMap(stops: trip.stops, pickup: pick, dropoff: drop, lang: lang)
                    .frame(height: 220)
                    .listRowInsets(EdgeInsets())
            }
            .listRowBackground(Theme.card)

            Section {
                HStack {
                    StateBadge(state: state)
                    Text(t("dir.\(trip.direction.rawValue)")).font(.subheadline)
                    Spacer()
                    Text(deadlineText(trip, store.now, t)).font(.footnote).foregroundStyle(.secondary)
                }
                LabeledContent(t("seats"), value: "\(trip.bookings.count) / \(trip.seats)")
            } footer: {
                if state == .closed || state == .enRoute {
                    Text(t("detail.locked"))
                }
            }

            .listRowBackground(Theme.card)

            Section {
                ForEach(trip.stops) { stop in
                    StopTimeRow(trip: trip, stop: stop, pick: pick, drop: drop, showNames: isDriver)
                }
            } header: {
                Text(t("detail.timeline"))
            } footer: {
                Text(t("detail.timelineFoot"))
            }

            .listRowBackground(Theme.card)

            if canBook {
                Section(t("detail.yourStops")) {
                    Picker(t("detail.pickup"), selection: $pickup) {
                        ForEach(trip.stops.dropLast()) { Text($0.name(lang)).tag($0.id) }
                    }
                    Picker(t("detail.dropoff"), selection: $dropoff) {
                        ForEach(stopsAfter(pickup, in: trip)) { Text($0.name(lang)).tag($0.id) }
                    }
                }
                .listRowBackground(Theme.card)
            }

            if let b = myBooking {
                Section(t("detail.booked")) {
                    LabeledContent(t("detail.pickup"),
                                   value: Corridor.stop(b.pickup).name(lang) + "  " + hm(trip.time(at: b.pickup)))
                    LabeledContent(t("detail.dropoff"),
                                   value: Corridor.stop(b.dropoff).name(lang) + "  " + hm(trip.time(at: b.dropoff)))
                    Label(t.f("detail.bring", trip.gift.item), systemImage: trip.gift.kind.symbol)
                    if state == .open || state == .full {
                        Button(t("detail.cancelBooking"), role: .destructive) { confirmCancelBooking = true }
                    }
                }
                .listRowBackground(Theme.card)
            }

            Section(t("detail.driver")) {
                HStack(spacing: 12) {
                    Avatar(account: driver, size: 44)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(driver.name(lang)).font(.headline)
                        Text(driver.affiliation(lang)).font(.footnote).foregroundStyle(.secondary)
                        if let car = driver.car {
                            Label(car, systemImage: "car.fill").font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                    Spacer()
                    Image(systemName: "checkmark.seal.fill").foregroundStyle(.blue)
                        .accessibilityLabel("Verified")
                }
            }

            .listRowBackground(Theme.card)

            Section {
                GiftRow(gift: trip.gift)
            } header: {
                Text(t("detail.gift"))
            } footer: {
                Text(t("detail.giftFoot"))
            }

            .listRowBackground(Theme.card)

            if isDriver {
                Section(t("detail.passengers")) {
                    if trip.bookings.isEmpty {
                        Text(t("detail.noPassengers")).foregroundStyle(.secondary)
                    }
                    ForEach(trip.bookings) { b in
                        let p = store.account(b.passengerID)
                        HStack(spacing: 12) {
                            Avatar(account: p, size: 32)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(p.name(lang))
                                Text(Corridor.stop(b.pickup).name(lang) + " → " + Corridor.stop(b.dropoff).name(lang))
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                .listRowBackground(Theme.card)
                if trip.completedAt == nil {
                    Section {
                        Button {
                            store.complete(trip.id)
                        } label: {
                            Label(t("detail.complete"), systemImage: "checkmark.circle")
                        }
                        if state != .enRoute {
                            Button(t("detail.cancelTrip"), role: .destructive) { confirmCancelTrip = true }
                        }
                    }
                    .listRowBackground(Theme.card)
                }
            }

            if trip.completedAt != nil && (isDriver || myBooking != nil) {
                Section(t("detail.saved")) {
                    CO2Breakdown(trip: trip, booking: isDriver ? nil : myBooking)
                }
                .listRowBackground(Theme.card)
            }
        }
        .themedList()
        .navigationTitle(t("detail.title"))
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(canBook)
        .safeAreaInset(edge: .bottom) {
            if canBook {
                bookBar(trip)
            }
        }
        .onAppear {
            if pickup.isEmpty {
                let candidates = Array(trip.stopIDs.dropLast())
                pickup = candidates.contains(me.homeStop) ? me.homeStop : (candidates.first ?? "")
                dropoff = trip.stopIDs.last ?? ""
            }
        }
        .onChange(of: pickup) {
            if !stopsAfter(pickup, in: trip).contains(where: { $0.id == dropoff }) {
                dropoff = trip.stopIDs.last ?? ""
            }
        }
        .confirmationDialog(t("detail.cancelBookingQ"), isPresented: $confirmCancelBooking, titleVisibility: .visible) {
            Button(t("detail.cancelBooking"), role: .destructive) { store.cancelBooking(trip.id) }
            Button(t("detail.keep"), role: .cancel) {}
        }
        .confirmationDialog(t("detail.cancelTripQ"), isPresented: $confirmCancelTrip, titleVisibility: .visible) {
            Button(t("detail.cancelTrip"), role: .destructive) {
                store.cancelTrip(trip.id)
                dismiss()
            }
            Button(t("detail.keep"), role: .cancel) {}
        }
    }

    /// Prominent green "Book" button; "Back" uses a neutral style (HIG reserves red for destructive actions).
    private func bookBar(_ trip: Trip) -> some View {
        let t = store.t
        return HStack(spacing: 12) {
            Button {
                dismiss()
            } label: {
                Label(t("detail.back"), systemImage: "chevron.backward")
                    .frame(minWidth: 80)
            }
            .buttonStyle(.bordered)
            .tint(.gray)
            .controlSize(.large)

            Button {
                store.book(trip.id, pickup: pickup, dropoff: dropoff)
            } label: {
                Label(t("detail.book"), systemImage: "checkmark")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.green)
            .controlSize(.large)
            .disabled(pickup.isEmpty || dropoff.isEmpty)
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .background(.bar)
    }
}

struct StopTimeRow: View {
    @Environment(AppStore.self) private var store
    let trip: Trip
    let stop: Stop
    let pick: String?
    let drop: String?
    let showNames: Bool

    var body: some View {
        let t = store.t
        let lang = store.language
        let isPick = stop.id == pick
        let isDrop = stop.id == drop
        let boards = trip.bookings.filter { $0.pickup == stop.id }.map { store.account($0.passengerID).name(lang) }
        let alights = trip.bookings.filter { $0.dropoff == stop.id }.map { store.account($0.passengerID).name(lang) }
        HStack(spacing: 12) {
            StopDot(kind: isPick ? .pickup : (isDrop ? .dropoff : .normal))
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text(stop.name(lang)).fontWeight(isPick || isDrop ? .semibold : .regular)
                if isPick { Text(t("detail.pickup")).font(.caption).foregroundStyle(.blue) }
                if isDrop { Text(t("detail.dropoff")).font(.caption).foregroundStyle(.red) }
                if showNames && !boards.isEmpty {
                    Text(t.f("detail.boards", boards.joined(separator: ", "))).font(.caption).foregroundStyle(.blue)
                }
                if showNames && !alights.isEmpty {
                    Text(t.f("detail.alights", alights.joined(separator: ", "))).font(.caption).foregroundStyle(.secondary)
                }
            }
            Spacer()
            Text(hm(trip.time(at: stop.id)))
                .font(.headline)
                .monospacedDigit()
        }
        .accessibilityElement(children: .combine)
    }
}
