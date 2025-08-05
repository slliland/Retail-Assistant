//
//  TypewriterText.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/4/25.
//

import SwiftUI

/// A SwiftUI view that types out text character-by-character, with optional looping.
struct TypewriterText: View {
    let text: String
    var typingSpeed: Double = 0.05        // seconds per character
    var loop: Bool = false                // whether to loop animation (e.g., for loading ellipsis)

    @State private var displayedText: String = ""
    @State private var timer: Timer? = nil
    @State private var currentIndex: Int = 0

    var body: some View {
        Text(displayedText)
            .onAppear { startTyping() }
            .onDisappear { stopTyping() }
            .lineLimit(nil)
            .multilineTextAlignment(.leading)
    }

    private func startTyping() {
        stopTyping()
        displayedText = ""
        currentIndex = 0

        timer = Timer.scheduledTimer(withTimeInterval: typingSpeed, repeats: true) { t in
            guard currentIndex < text.count else {
                if loop {
                    // reset for looping
                    displayedText = ""
                    currentIndex = 0
                } else {
                    stopTyping()
                }
                return
            }

            let idx = text.index(text.startIndex, offsetBy: currentIndex)
            displayedText.append(text[idx])
            currentIndex += 1
        }
    }

    private func stopTyping() {
        timer?.invalidate()
        timer = nil
    }
}

#if DEBUG
struct TypewriterText_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            TypewriterText(text: "Hello, welcome!", typingSpeed: 0.2)
                .chatText(.title)
            TypewriterText(text: "...", typingSpeed: 0.5, loop: true)
                .chatText(.title)
        }
        .padding()
    }
}
#endif
