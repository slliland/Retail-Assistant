//
//  AuthenticationManager.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/3/25.
//

import Foundation
import GoogleSignIn
import Supabase

@MainActor
final class AuthenticationManager: ObservableObject {
    // MARK: - Published State
    @Published private(set) var googleUser: GIDGoogleUser?
    @Published private(set) var supabaseSession: Session?
    
    /// Allows outside callers to update the session
        func updateSession(_ session: Session) {
            self.supabaseSession = session
        }

    // MARK: - Private Properties
    private let googleSignInHelper = GIDSignIn.sharedInstance
    private var authStateSubscription: Task<Void, Never>?

    // MARK: - Initialization & Deinit
    init() {
        restorePreviousGoogleSignIn()
        authStateSubscription = Task {
            for await state in supabase.auth.authStateChanges {
                supabaseSession = state.session
            }
        }
    }

    deinit {
        authStateSubscription?.cancel()
    }

    // MARK: - Sign-In Methods

    /// Sign in with Google OAuth
    func signInWithGoogle() async throws {
        guard let vc = await UIApplication.shared.getRootViewController() else {
            throw NSError(
                domain: "AuthManager",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Could not find root view controller."]
            )
        }
        let result = try await googleSignInHelper.signIn(withPresenting: vc)
        googleUser = result.user
    }

    /// Create account via email & password; session will be set on success
    func createAccountWithEmail(email: String, password: String) async throws {
        let response = try await supabase.auth.signUp(email: email, password: password)
        if let session = response.session {
            supabaseSession = session
        } else {
            throw NSError(
                domain: "AuthManager",
                code: -11,
                userInfo: [NSLocalizedDescriptionKey:
                    "Sign-up successful! Please confirm your email before logging in."
                ]
            )
        }
    }

    /// Sign in via email & password
    func signInWithEmail(email: String, password: String) async throws {
        let session = try await supabase.auth.signIn(email: email, password: password)
        supabaseSession = session
    }

    /// Sign in with GitHub OAuth
    func signInWithGitHub() async throws {
        let redirect = URL(string: "com.retailassistant://auth-callback")!
        let session = try await supabase.auth.signInWithOAuth(
            provider: .github,
            redirectTo: redirect
        )
        supabaseSession = session
    }

    // MARK: - Profile Management

    /// Update the current user’s metadata (name + optional avatar), then refresh session
    func updateUserProfile(newName: String, newAvatarData: Data?) async throws {
        guard let user = supabaseSession?.user else {
            throw NSError(
                domain: "AuthManager",
                code: -10,
                userInfo: [NSLocalizedDescriptionKey: "User not signed in to Supabase."]
            )
        }

        // Prepare metadata payload
        var metadata: [String: AnyJSON] = [
            "full_name": .string(newName)
        ]

        // If the user selected a new avatar image, upload it
        if let data = newAvatarData {
            let path = "\(user.id)/avatar.jpg"
            _ = try await supabase.storage
                .from("avatars")
                .upload(
                    path: path,
                    file: data,
                    options: .init(
                        cacheControl: "3600",
                        contentType: "image/jpeg",
                        upsert: true,
                        metadata: ["user_id": .string(user.id.uuidString)]  // cast UUID to String
                    )
                )
            let url = try await supabase.storage
                .from("avatars")
                .getPublicURL(path: path)
            metadata["avatar_url"] = .string(url.absoluteString)
        }

        // Send the metadata update to Supabase Auth
        _ = try await supabase.auth.update(user: .init(data: metadata))

        // 🚀 Refresh the session so our `supabaseSession.user.userMetadata` is updated
        let refreshed = try await supabase.auth.refreshSession()
        supabaseSession = refreshed
    }

    // MARK: - Sign-Out

    /// Sign out both Google and Supabase sessions
    func signOut() async throws {
        if googleUser != nil {
            googleSignInHelper.signOut()
            googleUser = nil
        }
        try await supabase.auth.signOut()
    }

    // MARK: - Helpers

    /// Restore a previous Google sign-in if available
    private func restorePreviousGoogleSignIn() {
        googleSignInHelper.restorePreviousSignIn { [weak self] user, _ in
            if let user = user {
                self?.googleUser = user
            }
        }
    }
}
