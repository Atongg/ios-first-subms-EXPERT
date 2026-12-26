import PhotosUI
import SwiftUI
import UIKit

struct EditProfileView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var name: String
    @State private var role: String
    @State private var bio: String
    @State private var customAvatarData: Data?
    @State private var selectedPhotoItem: PhotosPickerItem?

    private let isSaving: Bool
    @Binding private var errorMessage: String?
    private let onSave: (UserProfileModel) -> Void

    init(
        profile: UserProfileModel,
        isSaving: Bool = false,
        errorMessage: Binding<String?> = .constant(nil),
        onSave: @escaping (UserProfileModel) -> Void
    ) {
        _name = State(initialValue: profile.name)
        _role = State(initialValue: profile.role)
        _bio = State(initialValue: profile.bio)
        _customAvatarData = State(initialValue: profile.customAvatarData)
        self.isSaving = isSaving
        _errorMessage = errorMessage
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                avatarSection
                infoSection
                resetSection
            }
            .navigationTitle("Edit Profil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Batal") {
                        errorMessage = nil
                        dismiss()
                    }
                    .disabled(isSaving)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Simpan") {
                        saveChanges()
                    }
                    .disabled(!isFormValid || isSaving)
                }
            }
            .onChange(of: selectedPhotoItem) { _, newItem in
                Task {
                    await loadSelectedPhoto(newItem)
                }
            }
            .alert(
                "Gagal Menyimpan Profil",
                isPresented: Binding(
                    get: { errorMessage != nil },
                    set: { isPresented in
                        if !isPresented {
                            errorMessage = nil
                        }
                    }
                )
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    private var isFormValid: Bool {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedRole = role.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmedName.isEmpty && !trimmedRole.isEmpty
    }

    private var avatarSection: some View {
        Section("Foto Profil") {
            HStack {
                Spacer()
                ProfileAvatarView(customAvatarData: customAvatarData, size: 88, borderWidth: 2)
                Spacer()
            }
            .padding(.vertical, 6)

            PhotosPicker(
                selection: $selectedPhotoItem,
                matching: .images,
                photoLibrary: .shared()
            ) {
                Label("Pilih Foto dari Galeri", systemImage: "photo.on.rectangle")
            }

            if customAvatarData != nil {
                Button("Gunakan Foto Default", role: .destructive) {
                    customAvatarData = nil
                    selectedPhotoItem = nil
                }
            }
        }
    }

    private var infoSection: some View {
        Section("Informasi Profil") {
            VStack(alignment: .leading, spacing: 4) {
                Text("Nama Lengkap")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextField("Masukkan nama lengkap", text: $name)
                    .textContentType(.name)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Peran / Jabatan")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextField("Masukkan peran", text: $role)
                    .textContentType(.jobTitle)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Bio Singkat")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextField("Masukkan bio singkat", text: $bio, axis: .vertical)
                    .lineLimit(3...6)
            }
        }
    }

    private var resetSection: some View {
        Section {
            Button("Reset ke Data Default", role: .destructive) {
                let defaults = UserProfileModel.defaultProfile
                name = defaults.name
                role = defaults.role
                bio = defaults.bio
                customAvatarData = defaults.customAvatarData
                selectedPhotoItem = nil
            }
        } footer: {
            Text("Mengisi kembali nama, peran, bio, dan foto ke data awal.")
        }
    }

    private func saveChanges() {
        let updatedProfile = UserProfileModel(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            role: role.trimmingCharacters(in: .whitespacesAndNewlines),
            bio: bio.trimmingCharacters(in: .whitespacesAndNewlines),
            customAvatarData: customAvatarData
        )
        onSave(updatedProfile)
    }

    private func loadSelectedPhoto(_ item: PhotosPickerItem?) async {
        guard let item else { return }

        do {
            guard let rawData = try await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: rawData),
                  let compressedData = image.jpegData(compressionQuality: 0.85) else {
                errorMessage = "Gagal memproses foto yang dipilih."
                return
            }
            customAvatarData = compressedData
        } catch {
            errorMessage = "Gagal memuat foto dari galeri: \(error.localizedDescription)"
        }
    }
}
