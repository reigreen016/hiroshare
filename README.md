<p align="center">
  <img src="NoriAiSaijo/Assets.xcassets/AppIcon.appiconset/AppIcon.png" width="120" alt="hiroshare app icon">
</p>

# hiroshare

A campus ride-sharing iOS app prototype for the commute between **Hiroshima University (Higashi-Hiroshima Campus)** and **JR Saijo Station**, built for the L12 Group Work in *Urban and Data Science*.

Drivers with empty seats offer rides along a fixed bus-stop corridor. Passengers book a seat with one tap and thank the driver with a small gift instead of money. Every shared ride shows how much CO₂ was saved, grows your tree, and counts toward a monthly campus leaderboard.

Specification: [English](docs/SPEC.en.md) · [日本語](docs/SPEC.md)

> 広島大学 東広島キャンパス ⇄ JR西条駅の通学向けライドシェアアプリのプロトタイプです。仕様は [docs/SPEC.md](docs/SPEC.md)（日本語）を見てください。

## Features

- **Fixed pick-up points**: only six stops between Saijo Sta. and the campus, so drivers never make long detours
- **Automatic timeline**: estimated passing time at each stop, calculated from departure/arrival times and distance
- **10-minute deadline**: bookings close 10 minutes before departure; full rides close automatically
- **Gifts, not money**: drivers ask for a snack or small item (no paid rides, in line with Japan's Road Transport Act)
- **CO₂ savings**: "everyone drives alone" vs. "everyone shares" shown after each trip
- **Grow a tree & leaderboard**: monthly CO₂ savings grow a tree in six stages and rank you on campus
- **Japanese / English / Chinese**: switch instantly from the account menu
- **Demo accounts**: two drivers and two passengers you can switch between in one tap

## Requirements

- Xcode 16 or later
- iOS 17 or later (iPhone)
- No third-party dependencies (SwiftUI and MapKit only)

## Run it

1. Clone the repository and open `NoriAiSaijo.xcodeproj` in Xcode.
2. Select the **NoriAiSaijo** target → **Signing & Capabilities** → choose your own **Team** (a free Personal Team works). Change the bundle identifier if Xcode reports a conflict.
3. Pick an iPhone or a simulator as the run destination and press **Run**.

On a real iPhone, turn on Developer Mode and trust the developer certificate the first time (Settings → General → VPN & Device Management). Apps installed with a free Apple ID stop opening after 7 days; run from Xcode again to reinstall.

## Demo

Tap the avatar at the top right to switch accounts, change the language, or reset the demo data. Sample rides are always created relative to the current time, so the demo works whenever you run it.

| Account | Role |
|---|---|
| Kenta Sato | Driver |
| Mika Ito | Driver |
| Yuki Tanaka | Passenger (default) |
| Wang Lei | Passenger |

A typical flow: Kenta offers a ride → switch to Yuki and book it → switch back to Kenta and tap **Complete Trip (Demo)** → Yuki sees the CO₂ result and the tree grows → check the **Leaderboard**.

## Project structure

```
NoriAiSaijo/
├── NoriAiSaijoApp.swift      # App entry, tab bar, completion sheet
├── AppStore.swift            # State, actions, CO₂ totals, sample data
├── Models.swift              # Stops, accounts, gifts, trips, timeline & CO₂ maths
├── L10n.swift                # ja / en / zh strings
├── Components.swift          # Theme and shared views (header, cards, tree, CO₂ breakdown)
├── HomeView.swift
├── RidesViews.swift          # Find a ride (passenger) / Offer a ride (driver)
├── TripDetailView.swift      # Ride details and booking
├── TripsAndCommunity.swift   # My Trips, Leaderboard, completion
└── StopsMap.swift            # Apple Maps view of stops and routes
docs/
├── SPEC.en.md                # Specification (English)
└── SPEC.md                   # Specification (Japanese)
```

The Xcode project is still named `NoriAiSaijo` (the app's working title); the app itself is displayed as **hiroshare**.

## Notes

- This is a class prototype. All data stays on the device; there is no server, login, or payment.
- Bus-stop names and coordinates are approximate.
- CO₂ figures are estimates (0.13 kg-CO₂ per car-km). Drivers and passengers are both credited for the same saving, so leaderboard totals overstate the real reduction. See [docs/SPEC.en.md](docs/SPEC.en.md) §5.
- Names other than the four demo accounts on the leaderboard are sample data.
