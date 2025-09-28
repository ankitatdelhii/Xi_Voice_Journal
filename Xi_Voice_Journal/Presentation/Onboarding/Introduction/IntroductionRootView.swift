import SwiftUI

struct IntroductionRootView: View {
    @Environment(\.designSystem) private var ds
    @StateObject private var viewModel: IntroductionRootViewModel

    // Dependency injection entry; default creates a fresh VM.
    @MainActor
    init() {
        _viewModel = StateObject(wrappedValue: IntroductionRootViewModel())
    }

    @MainActor
    init(viewModel: IntroductionRootViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ds.palette.backgroundPrimary.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: ds.spacing.lg) {
                        // Header / Branding
                        VStack(alignment: .leading, spacing: ds.spacing.sm) {
                            Text(viewModel.title)
                                .font(.ds(ds.typography.sizeHero, weight: ds.typography.weightBold, family: ds.typography.familyPrimary))
                                .foregroundStyle(ds.gradientGoldAccent())
                                .mask(
                                    Text(viewModel.title)
                                        .font(.ds(ds.typography.sizeHero, weight: ds.typography.weightBold, family: ds.typography.familyPrimary))
                                )
                                .accessibilityAddTraits(.isHeader)

                            Text(viewModel.subtitle)
                                .font(.ds(ds.typography.sizeHeading, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                                .foregroundStyle(ds.palette.textSecondary)
                        }
                        .padding(.top, ds.spacing.xl)
                        .opacity(viewModel.hasAppeared ? 1 : 0)
                        .offset(y: viewModel.hasAppeared ? 0 : 12)

                        // Hero card with iconography
                        IntroductionHeroCardView()
                            .frame(maxWidth: .infinity)
                            .cardStyle(.promotional, design: ds)
                            .opacity(viewModel.hasAppeared ? 1 : 0)
                            .offset(y: viewModel.hasAppeared ? 0 : 16)
                            .animation(.spring(response: 0.6, dampingFraction: 0.8), value: viewModel.hasAppeared)

                        // Feature list
                        VStack(alignment: .leading, spacing: ds.spacing.md) {
                            ForEach(viewModel.features) { feature in
                                FeatureRowView(icon: feature.systemImage, title: feature.title, subtitle: feature.description)
                                    .cardStyle(.metric, design: ds)
                            }
                        }
                        .opacity(viewModel.hasAppeared ? 1 : 0)
                        .offset(y: viewModel.hasAppeared ? 0 : 14)
                    }
                    .padding(.horizontal, ds.spacing.lg)
                    .padding(.bottom, ds.spacing.xxl + ds.spacing.lg) // leave space for bottom CTA inset
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: ds.spacing.sm) {
                    Button(action: { viewModel.onGetStartedTap() }) {
                        Text("GET STARTED")
                            .textCase(.uppercase)
                    }
                    .buttonStyle(PrimaryButtonStyle(design: ds))
                    .padding(.horizontal, ds.spacing.lg)

                    // Subtle caption
                    Text("You can change settings anytime in the app.")
                        .font(.ds(ds.typography.sizeSmall, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                        .foregroundStyle(ds.palette.textTertiary)
                        .padding(.bottom, ds.spacing.sm)
                }
                .background(
                    ds.palette.backgroundSecondary.opacity(0.85)
                        .blur(radius: 8)
                        .ignoresSafeArea(edges: .bottom)
                )
            }
        }
        .onAppear { viewModel.onAppear() }
    }
}

#Preview {
    IntroductionRootView()
        .environment(\.designSystem, AppTheme.makeDesignSystem())
}
