//
//  WaveBackground.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/4/25.
//

import SwiftUI
import UIKit

/// A SwiftUI wrapper around the UIKit WaveAnimationView.
struct WaveBackground: UIViewRepresentable {
    /// Image mask you were using (optional).
    var maskImage: UIImage?
    /// Front/back wave colors
    var frontColor: UIColor
    var backColor: UIColor
    /// Wave parameters
    var waveHeight: CGFloat
    var waveDelay: CGFloat
    /// Progress binding to drive the fill level
    @Binding var progress: Float

    func makeUIView(context: Context) -> WaveAnimationView {
        let view = WaveAnimationView(frame: .zero, frontColor: frontColor, backColor: backColor)
        view.waveHeight = waveHeight
        view.waveDelay = waveDelay
        view.maskImage = maskImage
        view.startAnimation()
        return view
    }

    func updateUIView(_ uiView: WaveAnimationView, context: Context) {
        uiView.setProgress(progress)
    }
}
