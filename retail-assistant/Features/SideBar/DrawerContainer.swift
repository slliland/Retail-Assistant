//
//  DrawerContainer.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/2/25.
//

import SwiftUI

struct DrawerContainer<Content: View, Drawer: View>: View {
    @Binding var isOpen: Bool
    let drawerWidthRatio: CGFloat   // e.g. 0.78
    let dimOpacity: CGFloat         // e.g. 0.35
    let content: () -> Content
    let drawer: () -> Drawer

    init(
        isOpen: Binding<Bool>,
        drawerWidthRatio: CGFloat = 0.78,
        dimOpacity: CGFloat = 0.35,
        @ViewBuilder content: @escaping () -> Content,
        @ViewBuilder drawer: @escaping () -> Drawer
    ) {
        self._isOpen = isOpen
        self.drawerWidthRatio = drawerWidthRatio
        self.dimOpacity = dimOpacity
        self.content = content
        self.drawer = drawer
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                // Main app content
                content()
                    .disabled(isOpen) // prevent taps when drawer open
                    .overlay(
                        // Dim the content when drawer is open; tap to close
                        Color.black.opacity(isOpen ? dimOpacity : 0)
                            .ignoresSafeArea()
                            .animation(.easeInOut(duration: 0.2), value: isOpen)
                            .onTapGesture { if isOpen { withAnimation { isOpen = false } } }
                    )

                // Drawer on top
                drawer()
                    .frame(width: geo.size.width * drawerWidthRatio)
                    .frame(maxHeight: .infinity)
                    .background(.ultraThinMaterial) // subtle glass
                    .offset(x: isOpen ? 0 : -geo.size.width * drawerWidthRatio)
                    .animation(.interactiveSpring(response: 0.28, dampingFraction: 0.82), value: isOpen)
                    .gesture(
                        DragGesture(minimumDistance: 10)
                            .onEnded { v in
                                if v.translation.width < -60 { withAnimation { isOpen = false } }
                            }
                    )

                // Left-edge swipe to open
                Rectangle()
                    .fill(.clear)
                    .contentShape(Rectangle())
                    .frame(width: 18)
                    .onTapGesture {} // keep hit-testable
                    .gesture(
                        DragGesture(minimumDistance: 10)
                            .onEnded { v in
                                if v.translation.width > 40 { withAnimation { isOpen = true } }
                            }
                    )
            }
            .ignoresSafeArea(edges: .bottom)
        }
    }
}
