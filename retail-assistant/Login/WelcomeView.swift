//
//  WelcomeView.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/3/25.
//

import SwiftUI

struct WelcomeView: View {
    // MARK: - State Properties for Animation
    @State private var showTitle = false
    @State private var showScrollIndicator = false
    @State private var bounceArrow = false

    var body: some View {
        NavigationStack {
            ZStack {
                // LAYER 1: The full-screen image. Static background.
                GeometryReader { geo in
                    Image("Welcome")
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                }
                .ignoresSafeArea()

                // LAYER 2: Gradient overlay
                LinearGradient(
                    colors: [.black.opacity(0.4), .clear, .black.opacity(0.8)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                // LAYER 3: Animated title and arrow
                VStack {
                    Spacer()
                    Text("WELCOME")
                        .chatText(.title)
                        .scaleEffect(1.2)
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.9), radius: 50)
                        .opacity(showTitle ? 1 : 0)
                        .offset(y: showTitle ? 0 : 20)
                        .animation(.easeOut(duration: 1).delay(0.5), value: showTitle)
                    Spacer()
                }

                VStack {
                    Spacer()
                    Image(systemName: "chevron.down")
                        .chatText(.assistant)
                        .foregroundColor(.white.opacity(0.7))
                        .opacity(showScrollIndicator ? 1 : 0)
                        .offset(y: bounceArrow ? 10 : 0)
                        .animation(
                            .easeInOut(duration: 1).repeatForever(autoreverses: true),
                            value: bounceArrow
                        )
                        .animation(.easeIn(duration: 1).delay(1.5), value: showScrollIndicator)
                        .padding(.bottom, 40)
                }
                .allowsHitTesting(false)

                // LAYER 4: Scrollable card
                GeometryReader { geo in
                    ScrollView(showsIndicators: false) {
                        let additionalScroll: CGFloat = 100
                        let topCardPadding: CGFloat = 40
                        let cornerRadius: CGFloat = 30
                        let spacerHeight = geo.size.height - topCardPadding - cornerRadius + additionalScroll

                        Spacer()
                            .frame(height: spacerHeight)

                        VStack(spacing: 32) {
                            NavigationLink {
                                LoginView()
                            } label: {
                                Text("Sign In")
                                    .chatText(.assistant)
                                    .frame(maxWidth: geo.size.width * 0.8)
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.large)

                            NavigationLink {
                                SignUpView()
                            } label: {
                                Text("Sign Up")
                                    .chatText(.assistant)
                                    .frame(maxWidth: geo.size.width * 0.8)
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.large)

                            HStack {
                                Text("New around here?")
                                    .chatText(.assistant)
                                NavigationLink {
                                    SignUpView()
                                } label: {
                                    Text("Create an account")
                                        .chatText(.assistant)
                                        .fontWeight(.bold)
                                }
                            }
                            .chatText(.assistant)
                            .foregroundColor(.secondary)
                        }
                        .padding(.top, topCardPadding)
                        .padding(.bottom, 50)
                        .frame(width: geo.size.width)
                        .background(Color(.systemBackground))
                        .clipShape(
                            RoundedCorner(
                                corners: [.topLeft, .topRight],
                                radius: cornerRadius
                            )
                        )
                    }
                }
                .ignoresSafeArea()
            }
            .onAppear(perform: setupAnimations)
            .navigationBarHidden(true)
        }
    }

    private func setupAnimations() {
        showTitle = true
        showScrollIndicator = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
            bounceArrow = true
        }
    }
}

struct WelcomeView_Previews: PreviewProvider {
    static var previews: some View {
        WelcomeView()
    }
}
