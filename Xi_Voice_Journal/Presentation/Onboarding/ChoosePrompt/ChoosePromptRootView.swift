import SwiftUI

struct ChoosePromptRootView: View {
    @Environment(\.designSystem) private var ds
    @StateObject private var viewModel: ChoosePromptRootViewModel
    private let onContinue: ((JournalPrompt) -> Void)?
    private let showBack: Bool

    init(viewModel: ChoosePromptRootViewModel, onContinue: ((JournalPrompt) -> Void)? = nil, showBack: Bool = false) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.onContinue = onContinue
        self.showBack = showBack
    }

    var body: some View {
        ZStack {
            ds.palette.backgroundPrimary.ignoresSafeArea()

            VStack(alignment: .leading, spacing: ds.spacing.lg) {
                Text("Choose a prompt")
                    .font(.ds(ds.typography.sizeTitle, weight: ds.typography.weightBold, family: ds.typography.familyPrimary))
                    .foregroundStyle(ds.palette.textPrimary)
                    .padding(.top, ds.spacing.xl)

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: ds.spacing.md) {
                        ForEach(viewModel.prompts) { prompt in
                            PromptRowView(
                                prompt: prompt,
                                selected: viewModel.selected?.id == prompt.id
                            ) {
                                viewModel.select(prompt)
                            }
                        }
                    }
                    .padding(.bottom, ds.spacing.xl + ds.spacing.md)
                }
            }
            .padding(.horizontal, ds.spacing.lg)
        }
        .modifier(NavBarVisibility(hidden: !showBack))
        .onAppear { viewModel.onAppear() }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 0) {
                Button(action: {
                    if let selected = viewModel.selected { onContinue?(selected) }
                }) {
                    Text("CONTINUE")
                        .textCase(.uppercase)
                }
                .buttonStyle(PrimaryButtonStyle(design: ds))
                .padding(.horizontal, ds.spacing.lg)
                .padding(.vertical, ds.spacing.md)
                .opacity(viewModel.isValid ? 1.0 : 0.5)
                .disabled(!viewModel.isValid)
            }
            .background(
                ds.palette.backgroundSecondary.opacity(0.85)
                    .blur(radius: 8)
                    .ignoresSafeArea(edges: .bottom)
            )
        }
    }
}

private struct NavBarVisibility: ViewModifier {
    let hidden: Bool
    func body(content: Content) -> some View {
        if hidden {
            content.toolbar(.hidden, for: .navigationBar)
        } else { content }
    }
}

private struct PromptRowView: View {
    @Environment(\.designSystem) private var ds
    let prompt: JournalPrompt
    let selected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .top, spacing: ds.spacing.md) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(prompt.title)
                        .font(.ds(ds.typography.sizeHeading, weight: ds.typography.weightSemibold, family: ds.typography.familyPrimary))
                        .foregroundStyle(ds.palette.textPrimary)

                    Text(prompt.subtitle)
                        .font(.ds(ds.typography.sizeCaption, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                        .foregroundStyle(ds.palette.textSecondary)
                        .multilineTextAlignment(.leading)
                }

                Spacer()

                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(selected ? ds.palette.textAccent : ds.palette.textTertiary)
            }
            .padding(ds.spacing.md)
            .background(
                (selected ? ds.palette.backgroundSecondary.opacity(0.9) : ds.palette.backgroundSecondary.opacity(0.6))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(selected ? ds.gradientGoldAccent() : LinearGradient(colors: [Color.clear, Color.clear], startPoint: .leading, endPoint: .trailing), lineWidth: selected ? 1.5 : 0)
            )
            .animation(.easeInOut(duration: 0.15), value: selected)
        }
        .buttonStyle(.plain)
        .cardStyle(.metric, design: ds)
    }
}

#Preview {
    ChoosePromptRootView(viewModel: ChoosePromptRootViewModel())
        .environment(\.designSystem, AppTheme.makeDesignSystem())
}
