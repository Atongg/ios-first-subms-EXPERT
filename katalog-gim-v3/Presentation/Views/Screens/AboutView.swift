import SwiftUI

struct AboutView: View {
    @Bindable var viewModel: AboutViewModel

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            VStack(spacing: 12) {
                ProfileAvatarView(customAvatarData: viewModel.profile.customAvatarData)

                Text(viewModel.profile.name)
                    .font(.title2)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.center)

                Text(viewModel.profile.role)
                    .font(.subheadline)
                    .foregroundStyle(Color.accentColor)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.accentColor.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                if !viewModel.profile.bio.isEmpty {
                    Text(viewModel.profile.bio)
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
                    viewModel.errorMessage = nil
                    viewModel.isEditingProfile = true
                } label: {
                    Label("Edit Profil", systemImage: "square.and.pencil")
                }
            }
        }
        .sheet(isPresented: $viewModel.isEditingProfile) {
            EditProfileView(
                profile: viewModel.profile,
                isSaving: viewModel.isSaving,
                errorMessage: $viewModel.errorMessage
            ) { updatedProfile in
                viewModel.saveProfile(updatedProfile)
            }
        }
        .alert(
            "Terjadi Kesalahan",
            isPresented: Binding(
                get: { !viewModel.isEditingProfile && viewModel.errorMessage != nil },
                set: { isPresented in
                    if !isPresented {
                        viewModel.errorMessage = nil
                    }
                }
            )
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .onAppear {
            viewModel.loadProfile()
        }
    }
}
