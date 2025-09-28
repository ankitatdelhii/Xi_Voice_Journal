import SwiftUI

struct JournalingRootView: View {
    @Environment(\.designSystem) private var ds
    @StateObject private var viewModel: JournalingRootViewModel

    init(viewModel: JournalingRootViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        ZStack {
            ds.palette.backgroundPrimary.ignoresSafeArea()

            VStack(spacing: ds.spacing.xl) {
                // Prompt at top
                VStack(alignment: .leading, spacing: ds.spacing.sm) {
                    Text("Your Prompt")
                        .font(.ds(ds.typography.sizeCaption, weight: ds.typography.weightMedium, family: ds.typography.familySecondary))
                        .foregroundStyle(ds.palette.textTertiary)
                    Text(viewModel.prompt.title)
                        .font(.ds(ds.typography.sizeTitle, weight: ds.typography.weightBold, family: ds.typography.familyPrimary))
                        .foregroundStyle(ds.palette.textPrimary)
                    Text(viewModel.prompt.subtitle)
                        .font(.ds(ds.typography.sizeBody, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                        .foregroundStyle(ds.palette.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, ds.spacing.lg)
                .padding(.top, ds.spacing.xl)

                Spacer()

                // Pulsing center action
                PulsingActionButton(title: "Start Journal".uppercased()) {
                    // No recording start wiring yet
                }
                .padding(.vertical, ds.spacing.xl)

                Spacer()
                Spacer()
                Spacer()
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { viewModel.onAppear() }
    }
}

#Preview {
    let vm = JournalingRootViewModel(selectedPrompt: JournalPrompt(title: "Gratitude", subtitle: "What are three things you're grateful for today?"))
    return JournalingRootView(viewModel: vm)
        .environment(\.designSystem, AppTheme.makeDesignSystem())
}

