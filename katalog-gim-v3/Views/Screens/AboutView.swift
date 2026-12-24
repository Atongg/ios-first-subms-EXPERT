import SwiftUI

struct AboutView: View {
    private let profileStore: ProfileStoring

    @State private var profile: UserProfile
    @State private var isEditingProfile = false

    init(profileStore: ProfileStoring = ProfileStore.shared) {
        self.profileStore = profileStore
        _profile = State(initialValue: profileStore.loadProfile())
    }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            VStack(spacing: 12) {
                ProfileAvatarView(customAvatarData: profile.customAvatarData)

                Text(profile.name)
                    .font(.title2)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.center)

                Text(profile.role)
                    .font(.subheadline)
                    .foregroundStyle(Color.accentColor)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.accentColor.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                if !profile.bio.isEmpty {
                    Text(profile.bio)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 28)
            .frame(maxWidth: .infinity)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .padding(.horizontal, 24)
        }
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isEditingProfile = true
                } label: {
                    Label("Edit Profil", systemImage: "square.and.pencil")
                }
            }
        }
        .sheet(isPresented: $isEditingProfile) {
            EditProfileView(profile: profile) { updatedProfile in
                profileStore.saveProfile(updatedProfile)
                profile = profileStore.loadProfile()
            }
        }
        .onAppear {
            profile = profileStore.loadProfile()
        }
    }
}
