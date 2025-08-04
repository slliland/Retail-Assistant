//
//  AskView.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/2/25.
//

import SwiftUI

struct AskView: View {
    @Binding var conversation: Conversation
    @AppStorage("apiBaseURL") private var apiBaseURLString = "http://localhost:8000"
    private var api: APIClient {
        APIClient(baseURL: URL(string: apiBaseURLString)!)
    }

    @State private var messages: [ChatMessage] = [
        .init(role: .assistant, text: "Hi! Ask me about retail sales, trends, and drivers.")
    ]
    @State private var input = ""
    @State private var isSending = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(messages) { msg in
                            ChatBubbleRow(message: msg)
                                .id(msg.id)
                        }
                    }
                    .padding(.vertical, 12)
                    .onChange(of: messages.count) { _ in
                        if let last = messages.last?.id {
                            withAnimation { proxy.scrollTo(last, anchor: .bottom) }
                        }
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)

            ChatInputBar(text: $input, isSending: isSending) {
                await send()
            }
        }
        .toolbar {
            // Styled title only
            ToolbarItem(placement: .principal) {
                Text(conversation.title)
                    .chatText(.title)
                    .scaleEffect(0.7)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private func send() async {
        let question = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !question.isEmpty, !isSending else { return }
        isSending = true

        // 1) append user message
        messages.append(.init(role: .user, text: question))
        input = ""

        // 2) first‐question summary updates title
        let userCount = messages.filter { $0.role == .user }.count
        if userCount == 1 && conversation.title == "New chat" {
            Task {
                do {
                    let resp = try await api.summarize(text: question)
                    await MainActor.run {
                        conversation.title = resp.summary
                    }
                } catch {
                    print("⚠️ Summarize failed:", error)
                }
            }
        }

        // 3) placeholder while loading
        let placeholder = ChatMessage(role: .assistant, text: "…")
        messages.append(placeholder)

        // 4) fetch answer
        do {
            let response = try await api.ask(question: question, k: 6)
            if let idx = messages.firstIndex(where: { $0.id == placeholder.id }) {
                messages[idx] = .init(
                    role: .assistant,
                    text: response.answer,
                    sources: response.sources
                )
            }
        } catch {
            if let idx = messages.firstIndex(where: { $0.id == placeholder.id }) {
                messages[idx] = .init(role: .assistant, text: "Error: \(error.localizedDescription)")
            }
        }

        isSending = false
    }
}

/// The bottom input bar stays the same except placeholder uses chatText style.
private struct ChatInputBar: View {
    @Binding var text: String
    var isSending: Bool
    var send: () async -> Void
    @FocusState private var focused: Bool

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            ZStack(alignment: .topLeading) {
                TextEditor(text: $text)
                    .font(.body)
                    .padding(8)
                    .frame(minHeight: 38, maxHeight: 120)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color(uiColor: .secondarySystemBackground))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(Color(uiColor: .quaternarySystemFill), lineWidth: 0.5)
                    )
                    .focused($focused)
                    .submitLabel(.send)
                    .onSubmit { Task { await send() } }

                if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text("Ask about sales, trends…")
                        .chatText(.assistant)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 14)
                        .allowsHitTesting(false)
                }
            }

            Button {
                Task { await send() }
            } label: {
                if isSending {
                    ProgressView().padding(.horizontal, 6)
                } else {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 17, weight: .semibold))
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(isSending || text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(
            VisualEffectBlur(blurStyle: .systemUltraThinMaterial)
        )
        .accentColor(Color("AccentColor"))
        .tint(Color("AccentColor"))
    }
}

#if DEBUG
struct AskView_Previews: PreviewProvider {
    @State static private var convo = Conversation(title: "Preview Chat")
    static var previews: some View {
        NavigationStack {
            AskView(conversation: $convo)
        }
    }
}
#endif
