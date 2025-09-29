import SwiftUI

struct JournalingRootView: View {
    @Environment(\.designSystem) private var ds
    @EnvironmentObject private var appRouter: AppRouter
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

                // Speaking state Lottie (center)
                if viewModel.isRecording {
                    let active = viewModel.isWaveActive
                    Group {
                        if active {
                            LottieAnimView(filename: "happy")
                        } else {
                            LottieAnimView(filename: "sad")
                        }
                    }
                    .frame(width: 160, height: 160)
                }

                // Live transcription overlay
                TranscriptionOverlayView(lines: viewModel.displayLines)
                    .padding(.horizontal, ds.spacing.lg)

                // Pulsing center action (visible only before recording starts)
                if !viewModel.isRecording {
                    PulsingActionButton(title: "Start Journal".uppercased()) {
                        viewModel.startRecording()
                    }
                    .padding(.vertical, ds.spacing.xl)
                    .disabled(viewModel.startLocked)
                    .opacity(viewModel.startLocked ? 0.6 : 1)
                }

                Spacer()
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { viewModel.onAppear() }
        .safeAreaInset(edge: .bottom) {
            if viewModel.isRecording {
                HStack(spacing: ds.spacing.md) {
                    Button(action: { viewModel.togglePause() }) {
                        Text(viewModel.isPaused ? "Continue" : "Pause")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(SecondaryButtonStyle(design: ds))
                    .disabled(viewModel.controlsLocked)
                    .opacity(viewModel.controlsLocked ? 0.6 : 1)

                    Button(action: { viewModel.requestEnd() }) {
                        Text("End Journal")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PrimaryButtonStyle(design: ds))
                    .disabled(viewModel.controlsLocked)
                    .opacity(viewModel.controlsLocked ? 0.6 : 1)
                }
                .padding(.horizontal, ds.spacing.lg)
                .padding(.vertical, ds.spacing.md)
                .background(
                    ds.palette.backgroundSecondary.opacity(0.9)
                        .blur(radius: 8)
                        .ignoresSafeArea(edges: .bottom)
                )
            }
        }
        .overlay {
            if viewModel.showEndConfirmation {
                ConfirmDialogView(
                    title: "End Journal?",
                    message: "Do you want to end the journal now?",
                    cancelTitle: "Continue",
                    confirmTitle: "End",
                    onCancel: { viewModel.continueRecording() },
                    onConfirm: { viewModel.confirmEnd() }
                )
            }
        }
        .sheet(item: $viewModel.savedSession) { session in
            JournalSavedRootView(viewModel: JournalSavedRootViewModel(filename: session.filename, transcript: session.transcript, promptTitle: session.promptTitle, generatedTitle: session.generatedTitle, promptText: session.promptText))
                .environmentObject(appRouter)
        }
    }
}

@MainActor
private final class PreviewRecordingService: AudioRecordingServicing {
    var onEvent: ((RecordingEvent) -> Void)?
    var onTranscriptionPartial: ((String) -> Void)?
    var onTranscriptionFinal: ((String) -> Void)?
    var isRecording: Bool = false
    var isPaused: Bool = false
    func start() { isRecording = true; onEvent?(.started(filename: "Preview.m4a")); onTranscriptionPartial?("Hello this is a preview...") }
    func pause() { isPaused = true; onEvent?(.paused); onTranscriptionPartial?("") }
    func resume() { isPaused = false; onEvent?(.resumed); onTranscriptionPartial?("Resumed preview...") }
    func stop(completion: @escaping (String?) -> Void) { isRecording = false; isPaused = false; onEvent?(.stopped(filename: "Preview.m4a")); completion("Preview.m4a") }
}

#Preview {
    let service = PreviewRecordingService()
    let vm = JournalingRootViewModel(selectedPrompt: JournalPrompt(title: "Gratitude", subtitle: "What are three things you're grateful for today?"), recordingService: service)
    JournalingRootView(viewModel: vm)
        .environment(\.designSystem, AppTheme.makeDesignSystem())
}
