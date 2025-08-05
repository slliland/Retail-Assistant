//
//  retail_assistantApp.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/2/25.
//

import SwiftUI
import SwiftData
import UIKit
import GoogleSignIn

@main
struct retail_assistantApp: App {
    @State private var showDrawer = false
    @StateObject private var authManager = AuthenticationManager()
    @StateObject private var appState = AppState()

    // SwiftData container (unchanged)
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([ Item.self, User.self ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        return try! ModelContainer(for: schema, configurations: [config])
    }()

    init() {
        // Google Sign-In config
        let clientID = "160973661415-nio3khfli2dgim640ee2mqsjhe5lmcod.apps.googleusercontent.com"
        GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)

        // NAV BAR APPEARANCE: use Zapfino for inline titles
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .systemBackground
        appearance.titleTextAttributes = [
            .font: UIFont(name: "Zapfino", size: 20)!,
            .foregroundColor: UIColor.label
        ]
        appearance.largeTitleTextAttributes = [
            .font: UIFont(name: "Zapfino", size: 34)!,
            .foregroundColor: UIColor.label
        ]

        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
    }

    var body: some Scene {
      WindowGroup {
          ContentView(isDrawerOpen: $showDrawer)
              .environmentObject(authManager)
              .environmentObject(appState)
              .modelContainer(sharedModelContainer)
              .accentColor(Color("AccentColor"))
              .onOpenURL { url in
                  Task {
                      // 1) Complete the OAuth handshake
                      if let session = try? await supabase.auth.session(from: url) {
                          authManager.updateSession(session)
                      }
                  }
              }
          }
      }
  }
