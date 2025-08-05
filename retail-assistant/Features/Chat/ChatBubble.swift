//
//  ChatBubble.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/3/25.
//

import SwiftUI

/// A single chat message model.
public struct ChatMessage: Identifiable, Hashable {
    public enum Role { case user, assistant }
    public let id = UUID()
    public var role: Role
    public var text: String
    public var sources: [String]
    public var isLoading: Bool    // ← new flag

    public init(role: Role, text: String, sources: [String] = [], isLoading: Bool = false) {
        self.role = role
        self.text = text
        self.sources = sources
        self.isLoading = isLoading
    }
}

/// A speech-bubble shape with a curved tail.
struct SpeechBubble: Shape {
    var isUser: Bool
    var cornerRadius: CGFloat = 16
    var tailWidth: CGFloat  = 20
    var tailHeight: CGFloat = 12

    func path(in rect: CGRect) -> Path {
        let r = cornerRadius, tw = tailWidth, th = tailHeight
        let bodyRect = CGRect(x: 0, y: 0,
                              width: rect.width,
                              height: rect.height - th)
        var p = Path(roundedRect: bodyRect,
                     cornerSize: CGSize(width: r, height: r))
        if isUser {
            let start = CGPoint(x: rect.width - r - tw, y: bodyRect.maxY)
            let end   = CGPoint(x: rect.width - r,            y: bodyRect.maxY)
            let tip   = CGPoint(x: rect.width,                y: rect.height)
            p.move(to: start)
            p.addQuadCurve(to: end, control: tip)
        } else {
            let start = CGPoint(x: r,      y: bodyRect.maxY)
            let end   = CGPoint(x: r + tw, y: bodyRect.maxY)
            let tip   = CGPoint(x: 0,      y: rect.height)
            p.move(to: start)
            p.addQuadCurve(to: end, control: tip)
        }
        return p
    }
}

/// A single chat bubble row, handling user and assistant styles with link coloring and fixed loading.
public struct ChatBubbleRow: View {
    public let message: ChatMessage
    private var isUser: Bool { message.role == .user }

    public init(message: ChatMessage) {
        self.message = message
    }

    public var body: some View {
        HStack(alignment: .bottom) {
            if isUser { Spacer(minLength: 20) }

            VStack(alignment: .leading, spacing: 8) {
                Group {
                    if isUser {
                        Text(message.text)
                            .chatText(.user)
                            .frame(maxWidth: .infinity, alignment: .leading)

                    } else if message.isLoading {
                        LoadingDotsView()
                            .frame(height: 20)
                            .chatText(.assistant)

                    } else if message.text.contains("](") {
                        // Markdown link styling
                        if let attr = try? AttributedString(markdown: message.text) {
                            Text(attr)
                                .chatText(.assistant)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .environment(\._openURL, OpenURLAction(handler: { url in
                                    UIApplication.shared.open(url)
                                    return .handled
                                }))
                        } else {
                            TypewriterText(text: message.text, typingSpeed: 0.03)
                                .chatText(.assistant)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }

                    } else {
                        TypewriterText(text: message.text, typingSpeed: 0.03)
                            .chatText(.assistant)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }

                if !isUser && !message.sources.isEmpty {
                    DisclosureGroup {
                        VStack(alignment: .leading, spacing: 4) {
                            ForEach(message.sources, id: \.self) { src in
                                Text("• \(src)")
                                    .chatText(.sources)
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding(.top, 4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    } label: {
                        Text("Sources")
                            .chatText(.sources)
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding(.top, 12)
            .padding(.bottom, isUser ? 20 : 24)
            .padding(.horizontal, 12)
            .background(
                ZStack {
                    SpeechBubble(isUser: isUser)
                        .fill(.ultraThinMaterial)
                    SpeechBubble(isUser: isUser)
                        .fill(isUser
                              ? Color.blue.opacity(0.3)
                              : Color.secondary.opacity(0.12))
                }
            )
            .overlay(
                SpeechBubble(isUser: isUser)
                    .stroke(Color(uiColor: .quaternarySystemFill), lineWidth: 0.5)
            )
            .frame(maxWidth: UIScreen.main.bounds.width * 0.75,
                   alignment: isUser ? .trailing : .leading)

            if !isUser { Spacer(minLength: 20) }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
    }
}

// MARK: - Previews

typealias PreviewMessage = ChatMessage
struct ChatBubble_Previews: PreviewProvider {
    static var previews: some View {
        ScrollView {
            VStack(spacing: 20) {
                ChatBubbleRow(
                    message: PreviewMessage(
                        role: .assistant,
                        text: "Hello! Check this [report](https://example.com).",
                        sources: ["example.com/report"]
                    )
                )
                ChatBubbleRow(
                    message: PreviewMessage(
                        role: .user,
                        text: "Thanks! Summarize key findings."
                    )
                )
                ChatBubbleRow(
                    message: PreviewMessage(
                        role: .assistant,
                        text: "",
                        isLoading: true
                    )
                )
            }
            .padding()
            .background(Color(uiColor: .secondarySystemBackground))
        }
    }
}
