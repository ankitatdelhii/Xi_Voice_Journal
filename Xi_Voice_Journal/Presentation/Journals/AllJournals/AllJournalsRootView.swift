import SwiftUI
import SwiftData

struct AllJournalsRootView: View {
    @Environment(\.designSystem) private var ds
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = AllJournalsRootViewModel()

    var body: some View {
        List {
            ForEach(viewModel.items, id: \.id) { entry in
                VStack(alignment: .leading, spacing: 4) {
                    Text(entry.title)
                        .font(.ds(ds.typography.sizeHeading, weight: ds.typography.weightSemibold, family: ds.typography.familyPrimary))
                    if let snip = entry.snippet, !snip.isEmpty {
                        Text(snip)
                            .font(.ds(ds.typography.sizeCaption, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                            .foregroundStyle(ds.palette.textSecondary)
                    }
                }
                .padding(.vertical, 8)
            }
        }
        .listStyle(.plain)
        .navigationTitle("All Journals")
        .onAppear { initVM(); viewModel.onAppear() }
    }

    private func initVM() {
        viewModel.configure(journalHelper: JournalDataHelper(local: LocalDataClient(modelContext: modelContext)))
    }
}

#Preview {
    AllJournalsRootView()
        .environment(\.designSystem, AppTheme.makeDesignSystem())
}
