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
    @Published var isLoading = false

    override init() {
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
            isLoading = false
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        case .denied, .restricted:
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
            if let place = places?.first {
                self.placemark = place
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        isLoading = false
    }
}

struct LocationView: View {
    @EnvironmentObject private var locationManager: LocationManager
    @EnvironmentObject private var appState: AppState

    private var flagEmoji: String {
        guard let code = locationManager.placemark?.isoCountryCode else { return "🏳️" }
        return code
            .uppercased()
            .unicodeScalars
            .map { UnicodeScalar(127397 + $0.value)! }
            .map(String.init)
            .joined()
    }

    var body: some View {
        HStack {
            Text(flagEmoji)
                .font(.title2)

            Text(appState.placemarkText)
                .foregroundColor(.primary)

            Spacer()

            if locationManager.isLoading {
                LoadingDotsView()
                    .frame(width: 20, height: 20)
            }
            else if appState.didUpdateLocation {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(.green)
            }
            else {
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
        // Listen for new placemark and push into AppState
        .onChange(of: locationManager.placemark) { place in
            if let place = place {
                let text = "\(place.locality ?? "Unknown"), \(place.country ?? "")"
                appState.updatePlacemark(to: text)
            }
        }
    }
}

#if DEBUG
struct LocationView_Previews: PreviewProvider {
    static var previews: some View {
        LocationView()
            .environmentObject(LocationManager())
            .environmentObject(AppState())
            .previewLayout(.sizeThatFits)
            .padding()
    }
}
#endif
