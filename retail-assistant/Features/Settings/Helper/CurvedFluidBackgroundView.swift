//
//  CurvedFluidBackgroundView.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/4/24.
//

import SwiftUI

// MARK: — WaveShape

private struct WaveShape: Shape {
    var phase: CGFloat
    var amplitude: CGFloat
    var frequency: CGFloat

    func path(in rect: CGRect) -> Path {
        var p = Path()
        // Start at bottom-left
        p.move(to: CGPoint(x: 0, y: rect.height))
        // Draw the sine wave
        for x in stride(from: 0, through: rect.width, by: 1) {
            let pct   = x / rect.width
            let theta = pct * 2 * .pi * frequency + phase
            let y     = rect.midY + sin(theta) * amplitude
            p.addLine(to: CGPoint(x: x, y: y))
        }
        // Close to bottom-right and back
        p.addLine(to: CGPoint(x: rect.width, y: rect.height))
        p.closeSubpath()
        return p
    }
}

// MARK: — CurvedFluidBackgroundView

struct CurvedFluidBackgroundView: View {
    // Time reference for waves
    @State private var startTime = Date()

    /// Flip the curve direction if needed
    var isUpward: Bool = false

    private let leftColor  = Color.cyan.opacity(0.6)
    private let rightColor = Color.blue.opacity(0.6)

    var body: some View {
        ZStack {
            // 1) Animated waves are drawn first, at the bottom of the ZStack
            TimelineView(.animation) { timeline in
                let t = CGFloat(timeline.date.timeIntervalSince(startTime))

                ZStack {
                    WaveShape(phase: t, amplitude: 20, frequency: 1)
                        .fill(leftColor)
                    WaveShape(phase: t + .pi, amplitude: 20, frequency: 1)
                        .fill(rightColor)
                }
            }

            // 2) A frosted glass pane is layered on top, blurring the waves behind it.
            //    A very subtle gradient is overlaid as a color tint.
            Rectangle()
                .fill(.ultraThinMaterial)
                .overlay(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            // Opacity is reduced significantly for a subtle tint
                            Color.yellow.opacity(0.1),
                            Color.black.opacity(0.25)
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .ignoresSafeArea()
        }
        .mask(CurveShape(isUpward: isUpward))
        // No GeometryReader needed if its size isn't used
    }
}
