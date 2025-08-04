//
//  HistorySidebar.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/2/25.
//

import SwiftUI

struct Conversation: Identifiable, Hashable {
    let id = UUID()
    var title: String
}

struct HistorySidebar: View {
    @Binding var conversations: [Conversation]
    @Binding var selection: Conversation.ID?

    var body: some View {
        GeometryReader { geo in
            let rightInset: CGFloat = 105
            let leftInset: CGFloat  = -80
            let rowWidth = geo.size.width - leftInset - rightInset

            ZStack {
                // 1. Full-bleed background
                Image("BackgroundPage")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea(.all)

                // 2. Top/bottom gradients
                VStack(spacing: 0) {
                    LinearGradient(
                        colors: [Color.black.opacity(0.35), .clear],
                        startPoint: .top, endPoint: .bottom
                    )
                    .frame(height: 180)
                    Spacer(minLength: 0)
                    LinearGradient(
                        colors: [.clear, Color.black.opacity(0.35)],
                        startPoint: .top, endPoint: .bottom
                    )
                    .frame(height: 220)
                }
                .ignoresSafeArea(.all)

                // 3. Scrollable list
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 12) {
                        // — New chat
                        Button {
                            let newChat = Conversation(title: "New chat")
                            conversations.insert(newChat, at: 0)
                            selection = newChat.id
                        } label: {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                Text("New chat")
                                    .chatText(.assistant)
                                Spacer()
                            }
                            .foregroundStyle(.white)
                            .padding(.vertical, 14)
                            .padding(.horizontal, 16)
                        }
                        .buttonStyle(.plain)
                        .frame(width: rowWidth, alignment: .leading)
                        .background(glassBackground(selected: false))

                        // — Existing conversations
                        ForEach(conversations) { convo in
                            Button {
                                selection = convo.id
                            } label: {
                                HStack {
                                    Text(convo.title)
                                        .chatText(.assistant)
                                        .foregroundStyle(.white)
                                        .fixedSize(horizontal: false, vertical: true)
                                    Spacer()
                                }
                                .padding(.vertical, 14)
                                .padding(.horizontal, 16)
                            }
                            .buttonStyle(.plain)
                            .frame(width: rowWidth, alignment: .leading)
                            .background(glassBackground(selected: selection == convo.id))
                        }

                        // Home-indicator spacer
                        Color.clear.frame(height: 20)
                    }
                    .padding(.top, 8)
                    // ← apply separate left/right padding to the whole stack
                    .padding(.leading, leftInset)
                    .padding(.trailing, rightInset)
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("History")
                    .chatText(.title)
                    .scaleEffect(0.7)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        .toolbarBackground(.visible,        for: .navigationBar)
        .toolbarColorScheme(.dark,          for: .navigationBar)
    }

    // Frosted-glass style
    @ViewBuilder
    private func glassBackground(selected: Bool) -> some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(.thinMaterial)
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(
                        selected
                            ? Color.white.opacity(0.55)
                            : Color.white.opacity(0.30),
                        lineWidth: selected ? 1.5 : 1
                    )
            )
            .shadow(color: .black.opacity(0.10), radius: 6, x: 0, y: 2)
    }
}

// MARK: - Preview

struct HistorySidebar_Previews: PreviewProvider {
    struct Container: View {
        @State var convos = [
            Conversation(title: "First conversation"),
            Conversation(title: "Another chat"),
            Conversation(title: "Yujian’s last message")
        ]
        @State var selected: Conversation.ID? = nil

        var body: some View {
            NavigationStack {
                HistorySidebar(
                    conversations: $convos,
                    selection: $selected
                )
            }
            .frame(width: 300) // simulate drawer width
            .previewLayout(.sizeThatFits)
        }
    }

    static var previews: some View {
        Container()
            .previewDisplayName("History Sidebar")
    }
}
