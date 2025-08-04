//
//  EditProfileView.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/3/25.
//  Updated: fixed navigationTitle signature and styled with ChatTextStyle
//

import SwiftUI
import PhotosUI

struct EditProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var authManager: AuthenticationManager

    @State private var displayName: String
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var selectedImageData: Data?
    @State private var isSaving = false
    @State private var errorMessage: String?

    init(currentName: String) {
        _displayName = State(initialValue: currentName)
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header:
                    Text("Profile Picture")
                        .chatText(.assistant)
                ) {
                    HStack {
                        Spacer()
                        VStack(spacing: 12) {
                            if let data = selectedImageData,
                               let uiImage = UIImage(data: data) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 120, height: 120)
                                    .clipShape(Circle())
                            } else {
                                Image(systemName: "person.crop.circle.fill")
                                    .font(.system(size: 120))
                                    .foregroundColor(.gray.opacity(0.5))
                            }

                            PhotosPicker(
                                selection: $selectedPhoto,
                                matching: .images,
                                photoLibrary: .shared()
                            ) {
                                Text("Choose Photo")
                                    .chatText(.assistant)
                            }
                        }
                        Spacer()
                    }
                    .padding(.vertical)
                }

                Section(header:
                    Text("Display Name")
                        .chatText(.assistant)
                ) {
                    TextField("Name", text: $displayName)
                        .chatText(.assistant)
                }

                if let error = errorMessage {
                    Section {
                        Text(error)
                            .chatText(.sources)
                            .foregroundColor(.red)
                    }
                }
            }
            // Plain string here; styled via toolbar principal item
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Edit Profile")
                        .chatText(.title)
                        .scaleEffect(0.7)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .chatText(.assistant)
                }
                ToolbarItem(placement: .confirmationAction) {
                    if isSaving {
                        ProgressView()
                    } else {
                        Button("Save", action: saveProfile)
                            .chatText(.assistant)
                    }
                }
            }
            .onChange(of: selectedPhoto) { newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self) {
                        selectedImageData = data
                    }
                }
            }
            .accentColor(Color("AccentColor"))
            .tint(Color("AccentColor"))
        }
    }

    private func saveProfile() {
        Task {
            isSaving = true
            errorMessage = nil
            do {
                try await authManager.updateUserProfile(
                    newName: displayName,
                    newAvatarData: selectedImageData
                )
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
            }
            isSaving = false
        }
    }
}

#if DEBUG
struct EditProfileView_Previews: PreviewProvider {
    static var previews: some View {
        EditProfileView(currentName: "Jane Doe")
            .environmentObject(AuthenticationManager())
    }
}
#endif
