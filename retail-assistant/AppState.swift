//
//  AppState.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/4/25.
//

import SwiftUI

/// Holds global flags and persists them across tab switches and relaunch.
final class AppState: ObservableObject {
    // MARK: — AskView intro animation
    @AppStorage("hasSeenAskIntro") private var seenAskIntro: Bool = false
    @Published var showAskIntro: Bool = false

    // MARK: — Location update status
    @AppStorage("lastPlacemark") private var lastPlacemarkString: String?
    @Published var placemarkText: String = "Unknown"
    @Published var didUpdateLocation: Bool = false

    init() {
        // on first init, trigger intro if they've never seen it
        showAskIntro = !seenAskIntro

        // restore last location status
        if let last = lastPlacemarkString {
            placemarkText = last
            didUpdateLocation = true
        }
    }

    /// Call after AskView has finished its intro animation
    func markAskIntroSeen() {
        seenAskIntro = true
        showAskIntro = false
    }

    /// Save a new placemark
    func updatePlacemark(to newText: String) {
        placemarkText = newText
        lastPlacemarkString = newText
        didUpdateLocation = true
    }
}
