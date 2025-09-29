import SwiftUI

struct IntroductionRootView: View {
    @Environment(\.designSystem) private var ds
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel: IntroductionRootViewModel
    @StateObject private var router: OnboardingRouter

    // Dependency injection entry; default creates a fresh VM.
    @MainActor
    init() {
        _viewModel = StateObject(wrappedValue: IntroductionRootViewModel())
        _router = StateObject(wrappedValue: OnboardingRouter())
    }

    @MainActor
    init(viewModel: IntroductionRootViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
        _router = StateObject(wrappedValue: OnboardingRouter())
    }

    var body: some View {
        NavigationStack(path: $router.path) {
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
                    .padding(.bottom, ds.spacing.xl + ds.spacing.md) // leave space for bottom CTA inset
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 0) {
                    Button(action: { viewModel.onGetStartedTap() }) {
                        Text("GET STARTED")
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
            .navigationDestination(for: OnboardingRoute.self) { route in
                switch route {
                case .captureName:
                    CaptureNameRootView(viewModel: makeCaptureNameVM()) {
                        router.goToChoosePrompt()
                    }
                case .choosePrompt:
                    ChoosePromptRootView(viewModel: ChoosePromptRootViewModel()) { selected in
                        router.goToJournalInfo(prompt: selected)
                    }
                case .journalInfo(let selected):
                    JournalInfoRootView(viewModel: makeJournalInfoVM(selected: selected))
                case .journal(let selected):
                    JournalingRootView(viewModel: makeJournalingVM(prompt: selected))
                }
            }
        }
        .onAppear {
            if viewModel.didTapGetStarted == nil {
                viewModel.didTapGetStarted = { router.goToCaptureName() }
            }
            viewModel.onAppear()
        }
    }

    @MainActor
    private func makeCaptureNameVM() -> CaptureNameRootViewModel {
        let localClient = LocalDataClient(modelContext: modelContext)
        let helper = NameDataHelper(localData: localClient)
        return CaptureNameRootViewModel(nameDataHelper: helper)
    }

    @MainActor
    private func makeJournalInfoVM(selected: JournalPrompt) -> JournalInfoRootViewModel {
        let permission = MicrophonePermissionService()
        let vm = JournalInfoRootViewModel(permissionService: permission)
        vm.onPermissionGranted = { [weak router] in
            router?.goToJournal(prompt: selected)
        }
        return vm
    }

    @MainActor
    private func makeJournalingVM(prompt: JournalPrompt) -> JournalingRootViewModel {
        let driver = AVAudioRecorderDriver()
        let permission = MicrophonePermissionService()
        let transcriber = SpeechAudioToTextService()
        let service = AudioRecordingService(driver: driver, permissionService: permission, transcriber: transcriber)
        let helper = JournalDataHelper(local: LocalDataClient(modelContext: modelContext))
        return JournalingRootViewModel(selectedPrompt: prompt, recordingService: service, journalHelper: helper)
    }
}

#Preview {
    IntroductionRootView()
        .environment(\.designSystem, AppTheme.makeDesignSystem())
}
