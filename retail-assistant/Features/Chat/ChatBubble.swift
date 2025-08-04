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

    public init(role: Role, text: String, sources: [String] = []) {
        self.role = role
        self.text = text
        self.sources = sources
    }
}

/// A speech-bubble shape with an integrated, gently curved tail.
struct SpeechBubble: Shape {
    var isUser: Bool
    var cornerRadius: CGFloat = 16
    var tailWidth: CGFloat  = 20
    var tailHeight: CGFloat = 12

    func path(in rect: CGRect) -> Path {
        let r = cornerRadius, tw = tailWidth, th = tailHeight
        let bodyRect = CGRect(x: 0, y: 0, width: rect.width, height: rect.height - th)
        var p = Path(roundedRect: bodyRect, cornerSize: CGSize(width: r, height: r))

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

/// A single chat bubble row, handling both user and assistant styles.
public struct ChatBubbleRow: View {
    public let message: ChatMessage
    private var isUser: Bool { message.role == .user }

    public init(message: ChatMessage) {
        self.message = message
    }

    @ViewBuilder
    private func bubbleText(_ raw: String, kind: ChatTextStyle.Kind) -> some View {
        if let attr = try? AttributedString(markdown: raw) {
            Text(attr).chatText(kind)
        } else {
            Text(raw).chatText(kind)
        }
    }

    public var body: some View {
        HStack(alignment: .bottom) {
            if isUser { Spacer(minLength: 20) }

            // --- FIX START ---
            // The VStack should always align its internal content to the left
            // for readability, regardless of whether it's a user or assistant bubble.
            VStack(alignment: .leading, spacing: 8) {
            // --- FIX END ---
                
                // Main message text
                bubbleText(message.text, kind: isUser ? .user : .assistant)
                    // --- FIX START ---
                    // The text's frame alignment should also be leading.
                    // The bubble's position is handled by the parent HStack and its Spacer.
                    .frame(maxWidth: .infinity,
                           alignment: .leading)
                    // --- FIX END ---

                // Sources for assistant
                if !isUser && !message.sources.isEmpty {
                    DisclosureGroup {
                        VStack(alignment: .leading, spacing: 4) {
                            ForEach(message.sources, id: \.self) { src in
                                Text("• \(src)")
                                    .chatText(.sources)
                            }
                        }
                        .padding(.top, 4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    } label: {
                        Text("Sources")
                            .chatText(.sources)
                    }
                }
            }
            .padding(.top, 12)
            .padding(.bottom, isUser ? 20 : 24)
            .padding(.horizontal, 12)
            .background(
                ZStack {
                    SpeechBubble(isUser: isUser).fill(.ultraThinMaterial)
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
        .padding(.vertical, 8)    // vertical gutter
        .padding(.horizontal, 12) // horizontal margin to screen edges
    }
}

struct ChatBubble_Previews: PreviewProvider {
    static var previews: some View {
        ScrollView {
            VStack(spacing: 20) {
                ChatBubbleRow(
                    message: .init(role: .assistant,
                                   text: "Hello! Check this [report](https://example.com).",
                                   sources: ["example.com/report"])
                )
                ChatBubbleRow(
                    message: .init(role: .user,
                                   text: "Thanks! Summarize key findings.")
                )
            }
            .padding()
            .background(Color(uiColor: .secondarySystemBackground))
        }
    }
}






