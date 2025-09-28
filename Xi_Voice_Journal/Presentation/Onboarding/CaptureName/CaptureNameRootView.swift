import SwiftUI
import SwiftData

struct CaptureNameRootView: View {
    @Environment(\.designSystem) private var ds
    @FocusState private var nameFocused: Bool
    @StateObject private var viewModel: CaptureNameRootViewModel

    private let onContinue: (() -> Void)?

    init(viewModel: CaptureNameRootViewModel, onContinue: (() -> Void)? = nil) {
        self.onContinue = onContinue
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        ZStack {
            ds.palette.backgroundPrimary.ignoresSafeArea()

            VStack(alignment: .leading, spacing: ds.spacing.lg) {
                HStack(alignment: .firstTextBaseline, spacing: ds.spacing.lg) {
                    Text("I am")
                        .font(.ds(ds.typography.sizeHeading, weight: ds.typography.weightSemibold, family: ds.typography.familyPrimary))
                        .foregroundStyle(ds.palette.textSecondary)

                    TextField("Your name", text: $viewModel.name)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled(true)
                        .font(.ds(ds.typography.sizeHeading * 2, weight: ds.typography.weightBold, family: ds.typography.familyPrimary))
                        .foregroundStyle(ds.palette.accentGold)
                        .focused($nameFocused)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .padding(.top, ds.spacing.xl)

                Spacer()
            }
            .padding(.horizontal, ds.spacing.lg)
            .padding(.top, ds.spacing.xl)
        }
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await viewModel.onAppear()
            // Focus after a slight delay to ensure field is on-screen
            try? await Task.sleep(nanoseconds: 150_000_000)
            nameFocused = true
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 0) {
                Button(action: { Task {
                    if await viewModel.onContinueTap() {
                        onContinue?()
                    }
                } }) {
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

#Preview {
    // Minimal wiring for preview
    let client = PreviewLocalDataClient()
    let helper = NameDataHelper(localData: client)
    CaptureNameRootView(viewModel: CaptureNameRootViewModel(nameDataHelper: helper))
        .environment(\.designSystem, AppTheme.makeDesignSystem())
}

// Simple in-memory LocalDataClient for previews
@MainActor
private final class PreviewLocalDataClient: LocalDataClientProtocol {
    func fetchFirst<T>(_ type: T.Type, predicate: Predicate<T>?) throws -> T? where T : PersistentModel { nil }
    func fetchAll<T>(_ type: T.Type, predicate: Predicate<T>?, sortBy: [SortDescriptor<T>]) throws -> [T] where T : PersistentModel { [] }
    func insert<T>(_ model: T) throws where T : PersistentModel { }
    func delete<T>(_ model: T) throws where T : PersistentModel { }
    func deleteAll<T>(_ type: T.Type, predicate: Predicate<T>?) throws where T : PersistentModel { }
    func saveIfNeeded() throws { }
}
