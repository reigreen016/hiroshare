import SwiftUI
import MapKit

/// Apple Maps view of the fixed stops, with the driving route between them from MapKit Directions.
struct StopsMap: View {
    let stops: [Stop]
    var pickup: String? = nil
    var dropoff: String? = nil
    let lang: AppLanguage

    @State private var legs: [MKRoute] = []
    @State private var position: MapCameraPosition = .automatic

    private var key: String { stops.map(\.id).joined(separator: ",") }

    var body: some View {
        Map(position: $position) {
            if legs.isEmpty {
                MapPolyline(coordinates: stops.map(\.coordinate))
                    .stroke(Color.green.opacity(0.5), style: StrokeStyle(lineWidth: 4, lineCap: .round, dash: [2, 6]))
            }
            ForEach(Array(legs.enumerated()), id: \.offset) { _, leg in
                MapPolyline(leg.polyline)
                    .stroke(Color.green, style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
            }
            ForEach(stops) { stop in
                Annotation(stop.name(lang), coordinate: stop.coordinate) {
                    StopDot(kind: stop.id == pickup ? .pickup : (stop.id == dropoff ? .dropoff : .normal))
                }
            }
            UserAnnotation()
        }
        .mapStyle(.standard(pointsOfInterest: .including([.university, .publicTransport])))
        .mapControls {
            MapUserLocationButton()
            MapCompass()
        }
        .task(id: key) { await loadRoutes() }
    }

    private func loadRoutes() async {
        legs = []
        var result: [MKRoute] = []
        if stops.count > 1 {
            for i in 0..<(stops.count - 1) {
                if let r = await Self.route(stops[i].coordinate, stops[i + 1].coordinate) {
                    result.append(r)
                }
            }
        }
        legs = result
        position = .automatic
    }

    static func route(_ a: CLLocationCoordinate2D, _ b: CLLocationCoordinate2D) async -> MKRoute? {
        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: a))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: b))
        request.transportType = .automobile
        return try? await MKDirections(request: request).calculate().routes.first
    }
}

struct StopDot: View {
    enum Kind { case normal, pickup, dropoff }
    let kind: Kind

    var body: some View {
        switch kind {
        case .normal:
            Image(systemName: "bus.fill")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 22, height: 22)
                .background(Color.green, in: Circle())
                .overlay(Circle().stroke(.white, lineWidth: 2))
        case .pickup:
            Image(systemName: "figure.wave")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 30, height: 30)
                .background(Color.blue, in: Circle())
                .overlay(Circle().stroke(.white, lineWidth: 2.5))
        case .dropoff:
            Image(systemName: "flag.fill")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 30, height: 30)
                .background(Color.red, in: Circle())
                .overlay(Circle().stroke(.white, lineWidth: 2.5))
        }
    }
}
