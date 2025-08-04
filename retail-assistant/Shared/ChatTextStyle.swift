//
//  ChatTextStyle.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/2/25.
//


import SwiftUI

struct ChatTextStyle: ViewModifier {
    enum Kind { case title, user, assistant, sources, code }
    let kind: Kind

    func body(content: Content) -> some View {
        switch kind {
        case .title:
            // Largest, stylistic titles in Zapfino
            content
                .font(.custom(
                    "Zapfino",
                    size: UIFont.preferredFont(forTextStyle: .title1).pointSize
                ))
                .fontWeight(.semibold)

        case .user:
            // User messages in BigCalson at body size
            content
                .font(.custom(
                    "BigCalson",
                    size: UIFont.preferredFont(forTextStyle: .body).pointSize
                ))

        case .assistant:
            // Assistant messages in BigCalson at body size
            content
                .font(.custom(
                    "BigCalson",
                    size: UIFont.preferredFont(forTextStyle: .body).pointSize
                ))

        case .sources:
            // Sources in BigCalson at footnote size, italic
            content
                .font(.custom(
                    "BigCalson",
                    size: UIFont.preferredFont(forTextStyle: .footnote).pointSize
                ))
                .italic()
                .foregroundStyle(.secondary)

        case .code:
            // Code snippets in BigCalson at body size
            content
                .font(.custom(
                    "BigCalson",
                    size: UIFont.preferredFont(forTextStyle: .body).pointSize
                ))
        }
    }
}

extension View {
    func chatText(_ kind: ChatTextStyle.Kind) -> some View {
        modifier(ChatTextStyle(kind: kind))
    }
}
