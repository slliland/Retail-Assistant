//
//  LocationView.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/3/25.
//

import SwiftUI
import CoreLocation

@MainActor
class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    @Published var placemark: CLPlacemark?
    @Published var authorizationStatus: CLAuthorizationStatus
    @Published var isLoading = false

    override init() {
        self.authorizationStatus = manager.authorizationStatus
        super.init()
        manager.delegate = self
    }

    func requestLocation() {
        isLoading = true
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        default:
            // if denied/restricted, immediately stop loading
            isLoading = false
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        switch authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            // now that we have permission, actually request a location
            manager.requestLocation()
        case .denied, .restricted:
            // user said no—stop spinner
            isLoading = false
        default:
            break
        }
    }

    func locationManager(_ manager: CLLocationManager,
                         didUpdateLocations locations: [CLLocation]) {
        isLoading = false
        guard let loc = locations.first else { return }
        CLGeocoder().reverseGeocodeLocation(loc) { places, _ in
            self.placemark = places?.first
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        isLoading = false
    }
}

struct LocationView: View {
    @EnvironmentObject private var locationManager: LocationManager

    private var flagEmoji: String {
        guard let code = locationManager.placemark?.isoCountryCode else { return "🏳️" }
        return code
            .uppercased()
            .unicodeScalars
            .map { UnicodeScalar(127397 + $0.value)! }
            .map(String.init)
            .joined()
    }

    private var locationText: String {
        if let place = locationManager.placemark {
            return "\(place.locality ?? "Unknown"), \(place.country ?? "")"
        }
        return "Unknown"
    }

    var body: some View {
        HStack {
            Text(flagEmoji)
                .font(.title2)
            Text(locationText)
                .foregroundColor(.primary)
            Spacer()
            if locationManager.isLoading {
                ProgressView()
                    .controlSize(.small)
            } else {
                Button("Update") {
                    locationManager.requestLocation()
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
        }
        .padding(16)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(.ultraThinMaterial)
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.15), Color.blue.opacity(0.10)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .blendMode(.overlay)
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
            }
        )
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

struct LocationView_Previews: PreviewProvider {
    static var previews: some View {
        LocationView()
            .environmentObject(LocationManager())
            .previewLayout(.sizeThatFits)
            .padding()
    }
}
