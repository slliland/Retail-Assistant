//
//  SignUpView.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/3/25.
//

import SwiftUI

struct SignUpView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var authManager: AuthenticationManager

    @State private var email = ""
    @State private var password = ""
    @State private var fullName = ""
    @State private var signUpError: String?
    @State private var isSigningUp = false

    var body: some View {
        GeometryReader { geo in
            let headerHeight = geo.size.height * 0.35

            ZStack(alignment: .top) {
                Image("Sign-Up")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .blur(radius: 20)
                    .ignoresSafeArea()

                Image("Sign-Up")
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
                        Text("Create Account")
                            .chatText(.title)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.horizontal)

                        VStack(spacing: 16) {
                            TextField("Full Name", text: $fullName)
                                .chatText(.assistant)
                                .textContentType(.name)
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(10)

                            TextField("Email Address", text: $email)
                                .chatText(.assistant)
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                                .disableAutocorrection(true)
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(10)

                            SecureField("Password", text: $password)
                                .chatText(.assistant)
                                .textContentType(.newPassword)
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(10)
                        }
                        .frame(maxWidth: geo.size.width * 0.9)

                        if let signUpError = signUpError {
                            Text(signUpError)
                                .chatText(.assistant)
                                .foregroundColor(.red)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }

                        Button(action: handleSignUp) {
                            if isSigningUp {
                                ProgressView().tint(.white)
                            } else {
                                Text("Sign Up")
                                    .chatText(.assistant)
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, geo.size.width * 0.05)
                        .disabled(email.isEmpty || password.isEmpty || fullName.isEmpty)
                    }
                    .padding(.top, 30)
                    .padding(.bottom, 300)
                    .background(Color(.systemBackground))
                    .clipShape(RoundedCorner(corners: [.topLeft, .topRight], radius: 30))
                    .offset(y: -30)
                    .padding(.bottom, -30)
                }
                .ignoresSafeArea(edges: .top)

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

    private func handleSignUp() {
        Task {
            isSigningUp = true
            signUpError = nil
            do {
                try await authManager.createAccountWithEmail(email: email, password: password)
                try await authManager.updateUserProfile(newName: fullName, newAvatarData: nil)
                dismiss()
            } catch {
                signUpError = error.localizedDescription
            }
            isSigningUp = false
        }
    }
}

struct SignUpView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            SignUpView()
                .environmentObject(AuthenticationManager())
        }
    }
}
