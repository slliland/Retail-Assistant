//
//  AskView.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/2/25.
//  Updated: intro runs once; added debug logging.
//

import SwiftUI

struct AskView: View {
    @EnvironmentObject private var appState: AppState
    @Binding var conversation: Conversation
    @AppStorage("apiBaseURL") private var apiBaseURLString = "http://localhost:8000"
    private var api: APIClient {
        APIClient(baseURL: URL(string: apiBaseURLString)!)
    }

    @State private var messages: [ChatMessage] = []
    @State private var input = ""
    @State private var isSending = false

    var body: some View {
        VStack(spacing: 0) {
            // Animated intro bubble — only if they’ve never seen it
            if appState.showAskIntro {
                ChatBubbleRow(
                    message: .init(role: .assistant,
                                   text: "Hi! Ask me about retail sales, trends, and drivers.")
                )
                .padding(.vertical, 8)
                .onAppear {
                    print("[Debug] Intro bubble appeared.")
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                        print("[Debug] Intro animation complete; marking seen.")
                        appState.markAskIntroSeen()
                        messages = [
                            .init(role: .assistant,
                                  text: "Hi! Ask me about retail sales, trends, and drivers.")
                        ]
                        print("[Debug] Seeded static message; messages:", messages)
                    }
                }
            }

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
            ToolbarItem(placement: .principal) {
                Text(conversation.title)
                    .chatText(.title)
                    .scaleEffect(0.7)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            print("[Debug] AskView onAppear. showAskIntro=\(appState.showAskIntro), messages.isEmpty=\(messages.isEmpty)")
            if !appState.showAskIntro && messages.isEmpty {
                messages = [
                    .init(role: .assistant,
                          text: "Hi! Ask me about retail sales, trends, and drivers.")
                ]
                print("[Debug] Seeded static message onAppear; messages:", messages)
            }
        }
    }

    private func send() async {
        let question = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !question.isEmpty, !isSending else { return }
        isSending = true
        print("[Debug] send() started with question:", question)

        messages.append(.init(role: .user, text: question))
        input = ""

        // first-user-message → update title
        let userCount = messages.filter { $0.role == .user }.count
        if userCount == 1 && conversation.title == "New chat" {
            Task {
                do {
                    let resp = try await api.summarize(text: question)
                    await MainActor.run {
                        conversation.title = resp.summary
                        print("[Debug] Conversation title updated:", resp.summary)
                    }
                } catch {
                    print("[Debug] Summarize failed:", error)
                }
            }
        }

        // placeholder for loading indicator
        let placeholder = ChatMessage(
            role: .assistant,
            text: "",
            sources: [],
            isLoading: true
        )
        messages.append(placeholder)

        do {
            let response = try await api.ask(question: question, k: 6)
            if let idx = messages.firstIndex(where: { $0.id == placeholder.id }) {
                messages[idx] = .init(
                    role: .assistant,
                    text: response.answer,
                    sources: response.sources
                )
                print("[Debug] Received answer; updated messages at index \(idx).")
            }
        } catch {
            if let idx = messages.firstIndex(where: { $0.id == placeholder.id }) {
                messages[idx] = .init(
                    role: .assistant,
                    text: "Error: \(error.localizedDescription)"
                )
                print("[Debug] ask(...) failed; set error message at index \(idx):", error)
            }
        }

        isSending = false
        print("[Debug] send() completed.")
    }
}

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
                    .onSubmit { Task { print("[Debug] TextEditor submit"); await send() } }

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
                Task {
                    print("[Debug] Send button tapped")
                    await send()
                }
            } label: {
                if isSending {
                    LoadingDotsView()
                        .frame(width: 20, height: 20)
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
