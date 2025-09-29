import SwiftUI

struct JournalDetailRootView: View {
    @Environment(\.designSystem) private var ds
    @EnvironmentObject private var appRouter: AppRouter
    @Environment(\.dismiss) private var dismiss
    @StateObject private var vm: JournalDetailRootViewModel

    init(entry: JournalEntry) {
        _vm = StateObject(wrappedValue: JournalDetailRootViewModel(entry: entry))
    }

    var body: some View {
        ZStack {
            ds.palette.backgroundPrimary.ignoresSafeArea()
            VStack(alignment: .leading, spacing: ds.spacing.lg) {
                VStack(alignment: .leading, spacing: ds.spacing.xs) {
                    Text(vm.title)
                        .font(.ds(ds.typography.sizeTitle, weight: ds.typography.weightBold, family: ds.typography.familyPrimary))
                        .foregroundStyle(ds.palette.textPrimary)
                    HStack(spacing: ds.spacing.md) {
                        Text(vm.dateString).foregroundStyle(ds.palette.textSecondary)
                        Text(vm.timeString).foregroundStyle(ds.palette.textSecondary)
                    }
                    .font(.ds(ds.typography.sizeCaption, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                    if !vm.promptTitle.isEmpty {
                        Text("Prompt: \(vm.promptTitle)")
                            .font(.ds(ds.typography.sizeCaption, weight: ds.typography.weightMedium, family: ds.typography.familySecondary))
                            .foregroundStyle(ds.palette.textSecondary)
                    }
                    if !vm.promptText.isEmpty {
                        Text(vm.promptText)
                            .font(.ds(ds.typography.sizeCaption, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                            .foregroundStyle(ds.palette.textSecondary)
                    }
                }
                .padding(.horizontal, ds.spacing.lg)
                .padding(.top, ds.spacing.xl)

                // Player
                VStack(spacing: ds.spacing.md) {
                    HStack {
                        Button(action: { vm.togglePlay() }) {
                            Image(systemName: vm.isPlaying ? "pause.fill" : "play.fill")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundStyle(ds.palette.backgroundPrimary)
                                .frame(width: 44, height: 44)
                                .background(ds.gradientGoldAccent().clipShape(Circle()))
                        }
                        Slider(value: Binding(get: { vm.progress }, set: { _ in }), in: 0...1)
                            .tint(ds.palette.textAccent)
                    }
                }
                .padding(.horizontal, ds.spacing.lg)
                .cardStyle(.metric, design: ds)
                .padding(.horizontal, ds.spacing.lg)

                Text("Transcript")
                    .font(.ds(ds.typography.sizeHeading, weight: ds.typography.weightSemibold, family: ds.typography.familyPrimary))
                    .foregroundStyle(ds.palette.textPrimary)
                    .padding(.horizontal, ds.spacing.lg)
                ScrollView {
                    Text(vm.transcript)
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
        .onAppear { vm.onAppear() }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 0) {
                Button(action: { appRouter.route = .home; dismiss() }) {
                    Text("Go To Dashboard").textCase(.uppercase)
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
    }
}

#Preview {
    let entry = JournalEntry(title: "Gratitude today", snippet: "Felt grateful for family and health.", filePath: nil, promptTitle: "Gratitude", promptText: "What are three things you're grateful for today?", transcript: "Felt grateful for family and health.")
    return JournalDetailRootView(entry: entry)
        .environment(\.designSystem, AppTheme.makeDesignSystem())
        .environmentObject(AppRouter())
}

