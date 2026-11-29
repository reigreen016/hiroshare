# hiroshare Specification

[日本語版 (Japanese)](SPEC.md)

This is the specification for the hiroshare prototype, a ride-sharing (carpool) app for students and staff commuting between Hiroshima University's Higashi-Hiroshima Campus and JR Saijo Station. It was built for the class "L12 Group Work (Urban and Data Science)" and implements the requirements document our group wrote.

- Version: 1.0 (MVP)
- Platform: iOS 17 or later (iPhone)
- Built with: SwiftUI + MapKit (no third-party libraries)

---

## 1. Purpose and background

In Higashi-Hiroshima (the Saijo area), many people drive, and "solo driving" (one driver alone in a car) adds to commute congestion and CO₂ emissions. hiroshare matches empty seats among students and staff heading the same way, so more people ride in each car and fewer cars are on the road.

| Problem | Current situation | How the app helps |
|---|---|---|
| Too many solo drivers | Many people drive to campus alone | Matches passengers going the same way, so fewer cars are needed |
| Waiting for public transport | Time lost to infrequent or late buses | Offers shared rides that use the flexible schedules of private cars |
| Environmental impact | CO₂ from many cars making the same trip | Shows the CO₂ saved as numbers to raise awareness |

## 2. Users and roles

| Role | What they can do |
|---|---|
| Driver | Register a ride (departure and arrival times, stops, empty seats, the gift they would like) / see who has booked / complete a trip |
| Passenger | Find rides / choose pick-up and drop-off stops and book / cancel a booking (before the deadline only) |

In the MVP, each account has one role. For demos, there are four accounts with different roles that can be switched instantly in the app (§10).

## 3. Core rules

### 3.1 Pick-up points: fixed bus stops

To avoid delays from detours and to keep things simple for drivers, people get on and off only at fixed bus stops between Saijo Station and the university (requirements document 4.1, "fixed existing stops and landmarks").

| ID | Japanese | English | Chinese | Latitude | Longitude |
|---|---|---|---|---|---|
| saijo | 西条駅 | Saijo Sta. | 西条站 | 34.4314 | 132.7433 |
| city | 市役所前 | City Hall | 市政府前 | 34.4262 | 132.7425 |
| chuo | 西条中央 | Saijo Chuo | 西条中央 | 34.4195 | 132.7350 |
| shitami | 下見 | Shitami | 下见 | 34.4108 | 132.7225 |
| hucentral | 広大中央口 | HU Central Gate | 广大中央口 | 34.4048 | 132.7172 |
| hu | 広島大学 | Hiroshima Univ. | 广岛大学 | 34.4019 | 132.7128 |

- Stop names and coordinates are **approximate**. To match the real bus route (GTFS), edit `Corridor.stops` in `Models.swift`.
- There are two directions: "To campus" (toCampus) and "To station" (toStation). To station follows the stops above in reverse.

### 3.2 Thank-you gifts instead of money

Under Japan's Road Transport Act, carrying passengers for payment in a private car (known as *shirotaku*) is generally prohibited. The app therefore **handles no money at all**. When boarding, the passenger hands the driver the item the driver asked for (requirements document §3).

| Type | Examples |
|---|---|
| Snack | Pocky, Jagarico, Black Thunder |
| Premium sweets | Pocky Premium, Bâton d'or, Godiva |
| Food | Karaage-kun, Onigiri, Melon pan |
| Daily goods | Tissues, Wet wipes, Hand cream |
| Wishlist | An item from an Amazon wishlist |

The driver chooses a type, then types an item name or picks one of the suggestions.

### 3.3 Booking deadline and capacity

- Bookings close **10 minutes before departure**. After that, the passengers and route are fixed; no new bookings or cancellations are accepted.
- Each booking takes one seat. When no seats are left, the ride closes automatically (Full).
- Drivers are encouraged to register 30–60 minutes before departure (the registration screen shows a notice if departure is less than 30 minutes away).
- A ride cannot be registered if its deadline has already passed.

### 3.4 Ride states

The state is set automatically from the time and bookings (`Trip.state(at:)`).

| State | Condition (checked from top to bottom) |
|---|---|
| Completed | The driver tapped "Complete Trip" |
| En route | Current time ≥ departure time |
| Closed | Current time ≥ 10 minutes before departure |
| Full | No seats left |
| Open | None of the above |

Bookings can be made only when a ride is Open.

## 4. Estimated stop times

From the departure and arrival times the driver enters, each stop's estimated passing time is assigned **in proportion to distance** (requirements document 4.2).

```
Distance between stops  d(i, i+1) = straight-line distance × 1.3 (approximate road distance)
Cumulative distance     D(k)      = sum of d from the first stop to stop k
Passing time            T(k)      = departure + (arrival − departure) × D(k) / D(last)
```

- On the registration screen, the estimated time at each stop updates as soon as the times change.
- "Suggest Arrival from Distance" sets the arrival time assuming an average speed of 25 km/h (at least 5 minutes).
- The route drawn on the map comes from Apple Maps directions (MKDirections) and is not used in the calculation.

## 5. CO₂ savings

Following requirements document 6.1, the saving is the difference between "everyone drives alone" and "everyone shares the ride".

```
Emission factor e = 0.13 kg-CO₂ / km (estimate)

Solo scenario   = (driver's total distance + Σ each passenger's riding distance) × e
Shared scenario = driver's total distance × e
Saving          = solo − shared = Σ each passenger's riding distance × e
```

- A passenger's riding distance is the difference in cumulative distance between their pick-up and drop-off stops.
- Example: one passenger from Shitami to Hiroshima Univ. (about 1.7 km) saves about 0.23 kg. From Saijo Sta. to Hiroshima Univ. (about 5.8 km), about 0.75 kg.
- When a trip is completed, both the driver and the passengers see a completion screen showing the two scenarios and the saving.

**How savings are counted**

- Passenger: the saving for their own riding distance
- Driver: the total saving for that trip
- Monthly value = sample history (initial demo values) + savings from trips completed this month

**Caveats (future work)**

- The same saving is credited to both the driver and the passengers, so the leaderboard's total is larger than the real reduction.
- It assumes every passenger would otherwise have driven alone. For someone who would have taken the bus or cycled, the real saving is smaller.
- The emission factor of 0.13 is a provisional value. For presentations and reports, check it against official statistics (for example, the Ministry of Land, Infrastructure, Transport and Tourism's figure for private cars) and cite the source.

## 6. Growing a tree

Based on this month's CO₂ savings, the tree on the Home screen grows through six stages. The monthly goal is 20 kg, and a ring shows progress toward it.

| Stage | Name (Japanese / English / Chinese) | CO₂ saved |
|---|---|---|
| 0 | たね / Seed / 种子 | from 0 kg |
| 1 | 芽 / Sprout / 发芽 | from 2 kg |
| 2 | 双葉 / Seedling / 幼苗 | from 5 kg |
| 3 | 苗木 / Sapling / 树苗 | from 10 kg |
| 4 | 若木 / Young tree / 小树 | from 15 kg |
| 5 | 大きな木 / Tree / 大树 | from 20 kg |

## 7. Leaderboard

The four demo accounts and four sample members are ranked by this month's CO₂ savings. First place gets a trophy, and your own row has a "YOU" badge and a light green background. Each row shows the saving and a small icon of that person's tree stage. Everyone other than the demo accounts is sample data.

## 8. Screens

There are four tabs. The second tab depends on the role.

| Tab | Passenger | Driver |
|---|---|---|
| Home | This month's CO₂ and tree, next trip, "Find a Ride" button | Same (the button is "Offer a Ride") |
| Find / Offer | Choose a direction and see rides (open, closed, etc.) | Enter direction, stops, times, seats and gift, then register |
| My Trips | Your bookings (upcoming / completed) | Your rides (upcoming / completed) |
| Leaderboard | This month's CO₂ ranking | Same |

**Ride details screen**

- Map (stops and the Apple Maps route; pick-up in blue, drop-off in red)
- State, time left until the deadline, bookings / seats
- Timeline of stops and estimated passing times
- Passenger: choose pick-up and drop-off stops, a **green "Book" button** and a "Back" button; once booked, the item to bring and a cancel button (before the deadline only)
- Driver: passengers and their stops, "Complete Trip (Demo)", cancel the ride (before departure only)
- Driver information and the thank-you gift
- After completion: the CO₂ breakdown

**Completion screen:** shown to the driver immediately when the trip is completed, and to passengers the next time they open the app (or switch to their account). It shows the tree stage, the CO₂ breakdown and, for passengers, a reminder to hand over the gift.

## 9. Languages

The app supports Japanese, English and Chinese (Simplified), switched instantly from the account menu at the top right. Buttons, stop names, states, gift types, dates and so on all change. Strings are kept in a table in `L10n.swift` (key → [Japanese, English, Chinese]).

## 10. Demo accounts and sample data

Tap the avatar at the top right to switch accounts, change the language, or reset the demo data.

| Name | Role | Usual stop |
|---|---|---|
| 佐藤 健太 / Kenta Sato | Driver | Saijo Sta. |
| 伊藤 美香 / Mika Ito | Driver | Saijo Sta. |
| 田中 由紀 / Yuki Tanaka | Passenger (default account at launch) | Shitami |
| 王 磊 / Wang Lei | Passenger | City Hall |

Sample rides are created as "N minutes from now", so the following states are always available whenever you demo.

| Departure | Driver | State | Notes |
|---|---|---|---|
| In 5 minutes | Mika Ito | Closed | Shows a ride that is fixed after the deadline |
| In 35 minutes | Kenta Sato | Open | All stops; gift: Pocky |
| In 60 minutes | Mika Ito | Open | Gift: Pocky Premium |
| In 6 hours | Kenta Sato | Open | To station (evening) |
| Yesterday | Kenta Sato | Completed | For history |

Data is stored only on the device (UserDefaults); there is no server communication.

## 11. Design

- The app follows Apple's Human Interface Guidelines, using the standard tab bar, lists, sheets, confirmation dialogs and system fonts (Hiragino for Japanese, San Francisco for Latin letters and numbers).
- The top of each tab uses the same layout as the App Store's "Today" tab: the date above a large title, with the account button to the right of the title.
- A green theme (`Theme`) supports both light and dark mode.

| Use | Light | Dark |
|---|---|---|
| Accent (AccentColor) | #25704F | #73C78F |
| Background | #ECF3EE | #111915 |
| Card | #FFFFFF | #1E2923 |
| Home card | #256448 | #265F47 |
| Highlight (lime) | #CCE89E | #CCE89E |

- "Book" is a prominent green button. "Back" is gray rather than red, because the HIG reserves red for destructive actions such as deleting (the requirements document specified red).

## 12. Files

| File | Contents |
|---|---|
| `NoriAiSaijoApp.swift` | App entry point, tabs, completion screen and toast messages |
| `AppStore.swift` | State (rides, bookings, accounts, language); booking, registration and completion actions; CO₂ totals; sample data |
| `Models.swift` | Data types for stops, directions, accounts, gifts, rides and bookings; stop-time and CO₂ calculations |
| `L10n.swift` | Strings in three languages |
| `Components.swift` | Theme and shared views (header, cards, badges, tree drawing, CO₂ breakdown, etc.) |
| `HomeView.swift` | Home |
| `RidesViews.swift` | Find a ride (passenger), Offer a ride (driver) |
| `TripDetailView.swift` | Ride details and booking |
| `TripsAndCommunity.swift` | My Trips, Leaderboard, completion screen |
| `StopsMap.swift` | Map showing stops and routes |

## 13. Mapping to the requirements document

| Requirements document | Implementation |
|---|---|
| 2. Registering ride information / automatic ride plan | Registration screen, automatic stop times (§4) |
| 2. Booking (Book) / fixed at the 10-minute deadline | §3.3, §3.4 |
| 3. Gifts in kind | §3.2 |
| 4.1 Fixed existing stops | §3.1 |
| 4.2 Timeline management / capacity limit | §3.3, §4 |
| 5.1 Green Book button / red Back button | Book is green. Back is gray to follow the HIG (§11) |
| 5.2 Three languages | §9 |
| 6. Visualizing CO₂ savings | §5 (completion screen for each trip) |
| Added: growing a tree / leaderboard | §6, §7 |
| 7.2 Future features (dynamic detours, route optimization, real-time location) | Not implemented |

## 14. Future work

- A server and sign-in (verification with a Hiroshima University email address), and sharing data across devices
- Bus stops and travel times based on real route data (GTFS)
- Removing the double counting of CO₂, and accounting for passengers' usual mode of transport
- Future features from requirements document 7.2: dynamic detours to any point, route optimization for several passengers, and real-time vehicle location
- Reporting and ratings, and emergency contact
