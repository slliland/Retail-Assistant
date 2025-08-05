//
//  LoadingDotsView.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/4/25.
//

import SwiftUI

struct LoadingDotsView: View {
    @State private var animate = false
    private let dotCount = 3
    private let animationDuration: Double = 0.6

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<dotCount, id: \.self) { idx in
                Circle()
                    .frame(width: 8, height: 8)
                    .scaleEffect(animate
                                 ? 1.0 - CGFloat(idx) * 0.15  // successive dots slightly smaller
                                 : 0.5 + CGFloat(idx) * 0.1)  // invert on alternate phase
                    .opacity(animate ? 1 : 0.3)
                    .animation(
                        Animation.easeInOut(duration: animationDuration)
                            .delay(Double(idx) * (animationDuration / Double(dotCount)))
                            .repeatForever(autoreverses: true),
                        value: animate
                    )
            }
        }
        .onAppear { animate = true }
    }
}
