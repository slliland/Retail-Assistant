//
//  SettingsView.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/2/25.
//

import SwiftUI
import Supabase  // for AnyJSON

struct SettingsView: View {
    @EnvironmentObject private var authManager: AuthenticationManager
    @State private var showEditProfileSheet = false
    @StateObject private var locationManager = LocationManager()

    var body: some View {
        ZStack(alignment: .bottom) {
            Color(.systemGroupedBackground).ignoresSafeArea()

            ScrollView {
                VStack(spacing: 0) {
                    profileHeader
                        .background(
                            CurvedFluidBackgroundView(isUpward: true)
                                .shadow(color: Color.black.opacity(0.05), radius: 10, y: 5)
                        )
                        .onAppear {
                            // DEBUG
                            print("🛠️ metadata:", authManager.supabaseSession?.user.userMetadata ?? [:])
                            print("🛠️ userName →", userName)
                            print("🛠️ avatarURL →", avatarURL?.absoluteString ?? "nil")
                        }
                    Spacer(minLength: 120)
                }
            }
            .ignoresSafeArea(edges: .top)

            signOutButton
                .padding(.bottom)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Account")
                    .chatText(.title)
                    .scaleEffect(0.7)
            }
        }
        .sheet(isPresented: $showEditProfileSheet) {
            EditProfileView(currentName: userName)
                .environmentObject(authManager)
        }
    }

    private var profileHeader: some View {
        VStack(spacing: 16) {
            Spacer().frame(height: 80)

            ZStack {
                AsyncImage(url: avatarURL) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    default:
                        Image(systemName: "person.crop.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.gray.opacity(0.5))
                    }
                }
                .frame(width: 100, height: 100)
                .clipShape(Circle())
                .padding(8)
                .background(Circle().fill(.ultraThinMaterial))

                Button {
                    showEditProfileSheet = true
                } label: {
                    Image(systemName: "pencil.circle.fill")
                        .font(.title)
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(Color.white, Color.primary)
                        .shadow(radius: 2)
                }
                .offset(x: 40, y: 40)
            }
            .frame(height: 160)

            Text(userName)
                .chatText(.title)

            if let email = userEmail {
                Text(email)
                    .chatText(.assistant)
                    .foregroundColor(.secondary)
            }

            LocationView()
                .environmentObject(locationManager)
                .padding(.top, 4)

            Spacer().frame(height: 40)
        }
    }

    private var signOutButton: some View {
        Button(role: .destructive) {
            Task { try? await authManager.signOut() }
        } label: {
            Text("Sign Out")
                .chatText(.assistant)
                .foregroundColor(.white)
                .padding(.vertical, 12)
                .padding(.horizontal, 50)
                .background(Color(red: 0.8, green: 0.2, blue: 0.2))
                .cornerRadius(15)
                .shadow(radius: 5)
        }
    }

    // MARK: - Helpers

    private var userName: String {
        if let any = authManager.supabaseSession?.user.userMetadata["user_name"],
           case let .string(name) = any {
            return name
        }
        if let gName = authManager.googleUser?.profile?.name {
            return gName
        }
        return "User"
    }

    private var userEmail: String? {
        authManager.supabaseSession?.user.email
    }

    private var avatarURL: URL? {
        if let any = authManager.supabaseSession?.user.userMetadata["avatar_url"],
           case let .string(urlString) = any,
           let url = URL(string: urlString) {
            return url
        }
        return nil
    }
}

#Preview {
    NavigationStack {
        SettingsView()
            .environmentObject(AuthenticationManager())
    }
}
