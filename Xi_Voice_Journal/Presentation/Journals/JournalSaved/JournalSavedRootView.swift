import SwiftUI

struct JournalSavedRootView: View {
    @Environment(\.designSystem) private var ds
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var appRouter: AppRouter
    @StateObject private var viewModel: JournalSavedRootViewModel
    @State private var showHome = false

    init(viewModel: JournalSavedRootViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ds.palette.backgroundPrimary.ignoresSafeArea()
                VStack(alignment: .leading, spacing: ds.spacing.lg) {
                    VStack(alignment: .leading, spacing: ds.spacing.sm) {
                        Text(viewModel.generatedTitle)
                            .font(.ds(ds.typography.sizeTitle, weight: ds.typography.weightBold, family: ds.typography.familyPrimary))
                            .foregroundStyle(ds.palette.textPrimary)
                        Text("Prompt: \(viewModel.promptTitle)")
                            .font(.ds(ds.typography.sizeCaption, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                            .foregroundStyle(ds.palette.textSecondary)
                        if !viewModel.promptText.isEmpty {
                            Text(viewModel.promptText)
                                .font(.ds(ds.typography.sizeCaption, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                                .foregroundStyle(ds.palette.textSecondary)
                        }
                        Text(viewModel.filename)
                            .font(.ds(ds.typography.sizeCaption, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                            .foregroundStyle(ds.palette.textTertiary)
                    }
                    .padding(.horizontal, ds.spacing.lg)
                    .padding(.top, ds.spacing.xl)

                    // Audio player
                    VStack(spacing: ds.spacing.md) {
                        HStack {
                            Button(action: { viewModel.togglePlay() }) {
                                Image(systemName: viewModel.isPlaying ? "pause.fill" : "play.fill")
                                    .font(.system(size: 22, weight: .bold))
                                    .foregroundStyle(ds.palette.backgroundPrimary)
                                    .frame(width: 44, height: 44)
                                    .background(ds.gradientGoldAccent().clipShape(Circle()))
                            }
                            Slider(value: Binding(get: { viewModel.progress }, set: { _ in }), in: 0...1)
                                .tint(ds.palette.textAccent)
                        }
                    }
                    .padding(.horizontal, ds.spacing.lg)
                    .cardStyle(.metric, design: ds)
                    .padding(.horizontal, ds.spacing.lg)

                    // Transcript
                    Text("Transcript")
                        .font(.ds(ds.typography.sizeHeading, weight: ds.typography.weightSemibold, family: ds.typography.familyPrimary))
                        .foregroundStyle(ds.palette.textPrimary)
                        .padding(.horizontal, ds.spacing.lg)
                    ScrollView {
                        Text(viewModel.transcript)
                            .font(.ds(ds.typography.sizeBody, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                            .foregroundStyle(ds.palette.textSecondary)
                            .padding(ds.spacing.lg)
                    }
                    .background(ds.palette.backgroundSecondary.opacity(0.3).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous)))
                    .padding(.horizontal, ds.spacing.lg)

                    Spacer()
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 0) {
                    Button(action: {
                        if appRouter.route == .home {
                            appRouter.route = .onboarding
                            DispatchQueue.main.async { appRouter.route = .home }
                        } else {
                            appRouter.route = .home
                        }
                        dismiss()
                    }) {
                        Text("Continue").textCase(.uppercase)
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
            .onAppear { viewModel.onAppear() }
            // no-op: routing handled in button
        }
    }
}

#Preview {
    JournalSavedRootView(viewModel: JournalSavedRootViewModel(filename: "Journal 2025-09-29 12-00-00.m4a", transcript: "This is a sample transcript showing what was recorded today.", promptTitle: "Gratitude", generatedTitle: "Sample Transcript Showing", promptText: "What are three things you're grateful for today?"))
        .environment(\.designSystem, AppTheme.makeDesignSystem())
}
