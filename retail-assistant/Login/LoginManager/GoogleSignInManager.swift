//
//  GoogleSignInManager.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/3/25.
//

import Foundation
import GoogleSignIn
import SwiftUI

/// A helper class to wrap the Google Sign-In SDK logic and make it accessible to SwiftUI.
@MainActor
class GoogleSignInManager: ObservableObject {
    
    /// A published property to hold the signed-in user's information.
    @Published var user: GIDGoogleUser?
    
    /// Initiates the Google Sign-In flow.
    /// This method is asynchronous and can throw an error.
    func signIn() async throws {
        // Ensure we can get the top-most view controller to present the sign-in sheet.
        guard let presentingViewController = await UIApplication.shared.getRootViewController() else {
            throw NSError(domain: "GoogleSignInManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Could not find a root view controller."])
        }

        // Start the sign-in process and wait for the result.
        let signInResult = try await GIDSignIn.sharedInstance.signIn(withPresenting: presentingViewController)
        
        // After a successful sign-in, update the user property.
        self.user = signInResult.user
        
        // You can now access user information like:
        // let fullName = user.profile?.name
        // let email = user.profile?.email
    }
    
    /// Signs the current user out.
    func signOut() {
        GIDSignIn.sharedInstance.signOut()
        self.user = nil
    }
}


// MARK: - Helper to find the Root View Controller

/// A helper extension to find the top-most view controller, which is needed by the Google Sign-In SDK.
extension UIApplication {
    @MainActor
    func getRootViewController() -> UIViewController? {
        guard let windowScene = connectedScenes.first as? UIWindowScene else { return nil }
        guard let root = windowScene.windows.first?.rootViewController else { return nil }
        
        // Traverse the view controller hierarchy to find the one at the top.
        var topViewController = root
        while let presentedViewController = topViewController.presentedViewController {
            topViewController = presentedViewController
        }
        return topViewController
    }
}
