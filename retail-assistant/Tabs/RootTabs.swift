//  RootTabs.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/2/25.
//  Updated to pass Conversation binding into AskView

import SwiftUI
import UIKit

struct RootTabs: View {
    @Binding var showDrawer: Bool
    @Binding var conversations: [Conversation]
    @Binding var selection: Conversation.ID?

    @AppStorage("apiBaseURL") private var apiBaseURLString: String = "http://localhost:8000"
    @AppStorage("selectedAppTab") private var selectedTab: AppTab = .ask

    init(
        showDrawer: Binding<Bool>,
        conversations: Binding<[Conversation]>,
        selection: Binding<Conversation.ID?>
    ) {
        self._showDrawer = showDrawer
        self._conversations = conversations
        self._selection = selection
        UINavigationBar.appearance().tintColor = .black
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Group {
                    switch selectedTab {
                    case .ask:
                        // — if the user has tapped an existing convo, show it;
                        //   otherwise default to the very first one
                        if let sel = selection,
                           let idx = conversations.firstIndex(where: { $0.id == sel })
                        {
                            AskView(conversation: $conversations[idx])
                        } else {
                            AskView(conversation: $conversations[0])
                        }

                    case .reports:
                        ReportsView()

                    case .trends:
                        TrendsView()

                    case .settings:
                        SettingsView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .safeAreaInset(edge: .bottom) {
                    Color.clear.frame(height: 80)
                }

                TabBar(selectedTab: $selectedTab)
            }
            .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
            .toolbarBackground(.visible,        for: .navigationBar)
            .toolbarColorScheme(.light,          for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        withAnimation { showDrawer = true }
                    } label: {
                        Image(systemName: "sidebar.leading")
                    }
                    .accessibilityLabel("Show History")
                    .tint(.black)
                }
            }
            .navigationTitle(selectedTab.rawValue)
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear {
            selectedTab = .ask
        }
    }
}

struct RootTabs_Previews: PreviewProvider {
    static var previews: some View {
        // supply dummy bindings for preview
        RootTabs(
            showDrawer: .constant(false),
            conversations: .constant([Conversation(title: "New chat")]),
            selection: .constant(nil)
        )
        .environmentObject(AuthenticationManager())
    }
}
