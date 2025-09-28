import SwiftUI

struct JournalInfoRootView: View {
    @Environment(\.designSystem) private var ds
    @Environment(\.openURL) private var openURL
    @StateObject private var viewModel: JournalInfoRootViewModel

    init(viewModel: JournalInfoRootViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        ZStack {
            ds.palette.backgroundPrimary.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: ds.spacing.lg) {
                    // Header
                    HStack(spacing: ds.spacing.md) {
                        Image(systemName: "lock.shield.fill")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(ds.palette.textAccent)
                        Text(viewModel.title)
                            .font(.ds(ds.typography.sizeTitle, weight: ds.typography.weightBold, family: ds.typography.familyPrimary))
                            .foregroundStyle(ds.palette.textPrimary)
                    }
                    .padding(.top, ds.spacing.xl)
                    .opacity(viewModel.hasAppeared ? 1 : 0)
                    .offset(y: viewModel.hasAppeared ? 0 : 8)

                    VStack(alignment: .leading, spacing: ds.spacing.md) {
                        Text(viewModel.message)
                            .font(.ds(ds.typography.sizeBody, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                            .foregroundStyle(ds.palette.textSecondary)

                        HStack(alignment: .top, spacing: ds.spacing.md) {
                            Image(systemName: "mic.fill")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundStyle(ds.palette.textAccent)
                            Text(viewModel.permissionNote)
                                .font(.ds(ds.typography.sizeHeading, weight: ds.typography.weightSemibold, family: ds.typography.familyPrimary))
                                .foregroundStyle(ds.palette.textPrimary)
                        }
                        .padding(ds.spacing.md)
                        .background(
                            ds.palette.backgroundSecondary.opacity(0.7)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(ds.gradientGoldAccent(), lineWidth: 1)
                        )
                    }
                    .opacity(viewModel.hasAppeared ? 1 : 0)
                    .offset(y: viewModel.hasAppeared ? 0 : 10)

                    Spacer(minLength: ds.spacing.xl)
                }
                .padding(.horizontal, ds.spacing.lg)
                .padding(.bottom, ds.spacing.xl + ds.spacing.md)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { viewModel.onAppear() }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 0) {
                Button(action: { viewModel.onEnableTap() }) {
                    Text("Enable microphone")
                        .textCase(.uppercase)
                }
                .buttonStyle(PrimaryButtonStyle(design: ds))
                .padding(.horizontal, ds.spacing.lg)
                .padding(.vertical, ds.spacing.md)
            }
            .background(
                ds.palette.backgroundSecondary.opacity(0.85)
                    .blur(radius: 8)
                    .ignoresSafeArea(edges: .bottom)
            )
        }
        .alert("Microphone Access Needed", isPresented: $viewModel.showSettingsAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    openURL(url)
                }
            }
        } message: {
            Text("Please enable microphone access in Settings to continue recording your voice journal.")
        }
    }
}

#Preview {
    JournalInfoRootView(viewModel: JournalInfoRootViewModel(permissionService: MicrophonePermissionService()))
        .environment(\.designSystem, AppTheme.makeDesignSystem())
}
