//
//  ContentView.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/3/25.
//

import SwiftUI

struct ContentView: View {
    // Drawer open/closed
    @Binding var isDrawerOpen: Bool

    // Conversation history for the sidebar
    @State private var conversations: [Conversation] = [
        Conversation(title: "New chat")
    ]
    @State private var selection: Conversation.ID? = nil

    // ← Use the shared AuthManager, not a new one
    @EnvironmentObject private var authManager: AuthenticationManager

    var body: some View {
        Group {
            if authManager.googleUser != nil || authManager.supabaseSession != nil {
                // --- USER IS SIGNED IN ---
                DrawerContainer(
                    isOpen: $isDrawerOpen,
                    drawerWidthRatio: 0.78,
                    dimOpacity: 0.35
                ) {
                    // Main content
                    RootTabs(
                        showDrawer: $isDrawerOpen,
                        conversations: $conversations,
                        selection: $selection
                    )
                    .environmentObject(authManager)
                } drawer: {
                    // Sidebar content
                    NavigationStack {
                        HistorySidebar(
                            conversations: $conversations,
                            selection: $selection
                        )
                        .toolbar {
                            ToolbarItem(placement: .topBarLeading) {
                                Button {
                                    withAnimation { isDrawerOpen = false }
                                } label: {
                                    Image(systemName: "xmark")
                                }
                                .tint(.white)
                            }
                        }
                    }
                }
            } else {
                // --- USER IS NOT SIGNED IN ---
                WelcomeView()
                    .environmentObject(authManager)
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView(isDrawerOpen: .constant(false))
            .environmentObject(AuthenticationManager())
    }
}
