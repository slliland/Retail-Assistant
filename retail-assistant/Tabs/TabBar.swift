//
//  TabBar.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/2/25.
//

import SwiftUI
import UIKit

// ————————————————————————————————
// MARK: – AppTab
// ————————————————————————————————
enum AppTab: String, CaseIterable, Identifiable {
    case ask      = "Ask"
    case reports  = "Reports"
    case trends   = "Trends"
    case settings = "Settings"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .ask:      return "message"
        case .reports:  return "doc.text"
        case .trends:   return "chart.bar"
        case .settings: return "gearshape"
        }
    }
}

// ————————————————————————————————
// MARK: – Blur helper
// ————————————————————————————————
struct VisualEffectBlur: UIViewRepresentable {
    let blurStyle: UIBlurEffect.Style
    func makeUIView(context: Context) -> UIVisualEffectView {
        UIVisualEffectView(effect: UIBlurEffect(style: blurStyle))
    }
    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {}
}

// ————————————————————————————————
// MARK: – TabBar
// ————————————————————————————————
struct TabBar: View {
    @Binding var selectedTab: AppTab

    private let tabs = AppTab.allCases
    private let barHeight: CGFloat = 70
    private let sidePadding: CGFloat = 16
    private let indicatorOpacity: Double = 0.25

    var body: some View {
        GeometryReader { geo in
            let totalWidth = geo.size.width - sidePadding * 2
            let segmentWidth = totalWidth / CGFloat(tabs.count)
            let selectedIndex = tabs.firstIndex(of: selectedTab) ?? 0

            ZStack(alignment: .leading) {
                VisualEffectBlur(blurStyle: .systemUltraThinMaterial)
                    .clipShape(Capsule())
                    .padding(.horizontal, sidePadding)
                    .frame(height: barHeight)
                    .shadow(color: Color.black.opacity(0.1),
                            radius: 8, x: 0, y: 4)

                Capsule()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.blue, Color.yellow]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: segmentWidth, height: barHeight)
                    .offset(x: sidePadding + segmentWidth * CGFloat(selectedIndex))
                    .opacity(indicatorOpacity)
                    .animation(.interactiveSpring(response: 0.3, dampingFraction: 0.7),
                               value: selectedTab)

                HStack(spacing: 0) {
                    ForEach(tabs) { tab in
                        Button {
                            selectedTab = tab
                        } label: {
                            VStack(spacing: 4) {
                                Image(systemName: tab.icon)
                                    .symbolVariant(selectedTab == tab ? .fill : .none)
                                    .font(.system(size: 20, weight: .semibold))
                                Text(tab.rawValue)
                                    .scaleEffect(0.7)
                                    .chatText(.assistant)
                            }
                            .foregroundColor(selectedTab == tab ? .black : .gray)
                            .frame(width: segmentWidth, height: barHeight)
                        }
                    }
                }
                .padding(.horizontal, sidePadding)
            }
        }
        .frame(height: barHeight)
        .ignoresSafeArea(edges: .bottom)
    }
}

struct TabBar_Previews: PreviewProvider {
    @State private static var previewTab: AppTab = .ask

    static var previews: some View {
        TabBar(selectedTab: $previewTab)
            .previewLayout(.sizeThatFits)
            .padding()
            .background(Color.gray.opacity(0.2))
    }
}
