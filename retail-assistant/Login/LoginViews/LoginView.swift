//
//  LoginView.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/3/25.$
//

import SwiftUI

struct RoundedCorner: Shape {
    var corners: UIRectCorner
    var radius: CGFloat
    func path(in rect: CGRect) -> Path {
        let bezier = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(bezier.cgPath)
    }
}

struct LoginView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var authManager: AuthenticationManager
    
    @State private var email = ""
    @State private var password = ""
    @State private var signInError: String?
    @State private var isSigningIn = false

    var body: some View {
        GeometryReader { geo in
            let headerHeight = geo.size.height * 0.35

            ZStack(alignment: .top) {
                // background blur
                Image("Login")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .blur(radius: 20)
                    .ignoresSafeArea()

                // top header image with curved bottom
                Image("Login")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: headerHeight)
                    .clipped()
                    .clipShape(RoundedCorner(
                        corners: [.bottomLeft, .bottomRight],
                        radius: 30
                    ))
                    .ignoresSafeArea(edges: .top)

                ScrollView(showsIndicators: false) {
                    Color.clear.frame(height: headerHeight - 30)

                    VStack(spacing: 24) {
                        Text("Sign In")
                            .chatText(.title)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.horizontal)

                        VStack(spacing: 16) {
                            SocialLoginButton(
                                icon: .asset(name: "github-logo"),
                                title: "Sign in with GitHub"
                            ) { handleGitHubSignIn() }
                            SocialLoginButton(
                                icon: .asset(name: "google-logo"),
                                title: "Sign in with Google"
                            ) { handleGoogleSignIn() }
                        }
                        .frame(maxWidth: geo.size.width * 0.8)
                        .padding(.horizontal)

                        Text("or with your email")
                            .chatText(.assistant)
                            .foregroundColor(.secondary)

                        VStack(spacing: 16) {
                            TextField("Email address", text: $email)
                                .chatText(.assistant)
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                                .disableAutocorrection(true)
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(10)
                            
                            SecureField("Password", text: $password)
                                .chatText(.assistant)
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(10)
                        }
                        .frame(maxWidth: geo.size.width * 0.9)

                        Button(action: handleEmailSignIn) {
                            if isSigningIn {
                                ProgressView().tint(.white)
                            } else {
                                Text("Sign In")
                                    .chatText(.assistant)
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .disabled(email.isEmpty || password.isEmpty)
                        
                        HStack {
                            Text("Don't have an account?")
                                .chatText(.assistant)
                            NavigationLink {
                                SignUpView()
                            } label: {
                                Text("Sign Up")
                                    .chatText(.assistant)
                            }
                        }
                        .padding(.top)

                        if let signInError = signInError {
                            Text(signInError)
                                .chatText(.assistant)
                                .foregroundColor(.red)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }
                    }
                    .padding(.top, 30)
                    .padding(.bottom, 300)
                    .background(Color(.systemBackground))
                    .clipShape(RoundedCorner(
                        corners: [.topLeft, .topRight],
                        radius: 30
                    ))
                    .offset(y: -30)
                    .padding(.bottom, -30)
                }
                .ignoresSafeArea(edges: .top)
                
                // Back button to WelcomeView
                VStack {
                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "chevron.left")
                                .font(.body.weight(.bold))
                                .foregroundColor(.primary)
                                .padding(12)
                                .background(.ultraThinMaterial)
                                .clipShape(Circle())
                                .shadow(radius: 5)
                        }
                        .padding([.leading, .top])
                        Spacer()
                    }
                    Spacer()
                }
            }
        }
        .navigationBarHidden(true)
    }
    
    private func handleEmailSignIn() {
        Task {
            isSigningIn = true
            signInError = nil
            do {
                try await authManager.signInWithEmail(
                    email: email,
                    password: password
                )
                dismiss()
            } catch {
                signInError = error.localizedDescription
            }
            isSigningIn = false
        }
    }

    private func handleGoogleSignIn() {
        Task {
            do {
                try await authManager.signInWithGoogle()
                dismiss()
            } catch {
                // handle or show error
            }
        }
    }

    private func handleGitHubSignIn() {
        isSigningIn = true
        signInError = nil

        Task {
            do {
                try await authManager.signInWithGitHub()
                dismiss()
            } catch {
                signInError = error.localizedDescription
            }
            isSigningIn = false
        }
    }
}

#Preview {
    NavigationStack {
        LoginView()
            .environmentObject(AuthenticationManager())
    }
}
