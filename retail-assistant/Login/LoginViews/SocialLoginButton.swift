//
//  SocialLoginButton.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/3/25.
//

import SwiftUI

/// An enum to specify the type of icon to be used in the button.
/// This ensures we use the correct SwiftUI Image initializer.
enum IconType {
    case sfSymbol(name: String) // For icons from Apple's SF Symbols (e.g., "applelogo")
    case asset(name: String)    // For custom images in your Assets.xcassets (e.g., "google-logo")
}

struct SocialLoginButton: View {
    let icon: IconType // The button now takes an IconType
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                // This helper function builds the correct Image view
                iconView()
                    .frame(width: 24, height: 24)
                
                Spacer()
                
                Text(title)
                    .font(.headline)
                
                Spacer()
            }
            .foregroundColor(.primary)
            .padding()
            .background(Color.white)
            .clipShape(Capsule())
            .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
        }
    }
    
    /// A private helper view builder that constructs the appropriate Image
    /// based on whether the icon is a system symbol or a custom asset.
    @ViewBuilder
    private func iconView() -> some View {
        switch icon {
        case .sfSymbol(let name):
            // Use Image(systemName:) for SF Symbols
            Image(systemName: name)
                .font(.title2) // Font sizing is a good way to scale SF Symbols
            
        case .asset(let name):
            // Use Image() for custom assets
            Image(name)
                .resizable()
                .scaledToFit()
        }
    }
}

// MARK: - Preview

struct SocialLoginButton_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            // Example of a button using an SF Symbol
            SocialLoginButton(
                icon: .sfSymbol(name: "applelogo"),
                title: "Sign in with Apple",
                action: { print("Apple Tapped") }
            )
            
            // Example of a button using a custom asset.
            // Note: This preview will only work if you have an image
            // named "google-logo" in your Assets.xcassets.
            SocialLoginButton(
                icon: .asset(name: "google-logo"),
                title: "Sign in with Google",
                action: { print("Google Tapped") }
            )
        }
        .padding()
        .background(Color(.systemGray6))
        .previewLayout(.sizeThatFits)
        .chatText(.assistant)
    }
}
