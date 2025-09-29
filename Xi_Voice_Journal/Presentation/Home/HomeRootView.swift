import SwiftUI
import SwiftData

struct HomeRootView: View {
    @Environment(\.designSystem) private var ds
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = HomeRootViewModel()
    @State private var path: [HomeRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                ds.palette.backgroundPrimary.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: ds.spacing.lg) {
                        // Greeting
                        VStack(alignment: .leading, spacing: ds.spacing.xs) {
                            Text("Hi, \(viewModel.greetingName)")
                                .font(.ds(ds.typography.sizeTitle, weight: ds.typography.weightBold, family: ds.typography.familyPrimary))
                                .foregroundStyle(ds.palette.textPrimary)
                            Text(viewModel.subtitle)
                                .font(.ds(ds.typography.sizeHeading, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                                .foregroundStyle(ds.palette.textSecondary)
                        }
                        .padding(.horizontal, ds.spacing.lg)
                        .padding(.top, ds.spacing.xl)

                        // Today's Journal Card
                        VStack(alignment: .leading, spacing: ds.spacing.sm) {
                            HStack {
                                Text("Today's Journal")
                                    .font(.ds(ds.typography.sizeHeading, weight: ds.typography.weightSemibold, family: ds.typography.familyPrimary))
                                    .foregroundStyle(ds.palette.textPrimary)
                                Spacer()
                            }
                            if viewModel.hasToday {
                                Text(viewModel.todayTitle ?? "")
                                    .font(.ds(ds.typography.sizeBody, weight: ds.typography.weightSemibold, family: ds.typography.familyPrimary))
                                    .foregroundStyle(ds.palette.textPrimary)
                                if let snippet = viewModel.todaySnippet, !snippet.isEmpty {
                                    Text(snippet)
                                        .font(.ds(ds.typography.sizeCaption, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                                        .foregroundStyle(ds.palette.textSecondary)
                                }
                                if let file = viewModel.todayFilePath, !file.isEmpty {
                                    MiniAudioPlayerView(filename: file)
                                }
                            } else {
                                Text("No entry for today."
                                )
                                .font(.ds(ds.typography.sizeBody, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                                .foregroundStyle(ds.palette.textSecondary)
                                Button(action: { path.append(.startJournaling) }) {
                                    Text("Add today's journal")
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(PrimaryButtonStyle(design: ds))
                            }
                        }
                        .cardStyle(.stats, design: ds)
                        .padding(.horizontal, ds.spacing.lg)

                        // All Journals Card
                        VStack(alignment: .leading, spacing: ds.spacing.sm) {
                            HStack {
                                Text("All Journals")
                                    .font(.ds(ds.typography.sizeHeading, weight: ds.typography.weightSemibold, family: ds.typography.familyPrimary))
                                    .foregroundStyle(ds.palette.textPrimary)
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(ds.palette.textSecondary)
                            }
                            Text("Browse your voice journals")
                                .font(.ds(ds.typography.sizeCaption, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                                .foregroundStyle(ds.palette.textSecondary)
                        }
                        .cardStyle(.metric, design: ds)
                        .padding(.horizontal, ds.spacing.lg)
                        .onTapGesture { path.append(.allJournals) }

                        // Random quote
                        Text("“\(viewModel.quote)”")
                            .font(.ds(ds.typography.sizeBody, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                            .foregroundStyle(ds.palette.textTertiary)
                            .padding(.horizontal, ds.spacing.lg)
                            .padding(.vertical, ds.spacing.lg)
                    }
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: HomeRoute.self) { route in
                switch route {
                case .allJournals:
                    AllJournalsRootView()
                case .startJournaling:
                    JournalingRootView(viewModel: makeJournalingVM())
                }
            }
            .onAppear { initVM() }
        }
    }

    private func initVM() {
        let local = LocalDataClient(modelContext: modelContext)
        viewModel.configure(nameHelper: NameDataHelper(localData: local), journalHelper: JournalDataHelper(local: local))
        viewModel.onAppear()
    }

    private func makeJournalingVM() -> JournalingRootViewModel {
        let driver = AVAudioRecorderDriver()
        let permission = MicrophonePermissionService()
        let transcriber = SpeechAudioToTextService()
        let service = AudioRecordingService(driver: driver, permissionService: permission, transcriber: transcriber)
        return JournalingRootViewModel(selectedPrompt: JournalPrompt(title: "Today's Journal", subtitle: "Speak your thoughts"), recordingService: service)
    }
}

enum HomeRoute: Hashable { case allJournals, startJournaling }

#Preview {
    HomeRootView()
        .environment(\.designSystem, AppTheme.makeDesignSystem())
}
