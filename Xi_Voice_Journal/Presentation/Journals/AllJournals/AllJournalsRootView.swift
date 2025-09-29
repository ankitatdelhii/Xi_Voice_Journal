import SwiftUI
import SwiftData

struct AllJournalsRootView: View {
    @Environment(\.designSystem) private var ds
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = AllJournalsRootViewModel()

    var body: some View {
        ZStack {
            ds.palette.backgroundPrimary.ignoresSafeArea()
            List {
                ForEach(viewModel.items, id: \.id) { entry in
                    NavigationLink {
                        JournalDetailRootView(entry: entry)
                    } label: {
                        VStack(alignment: .leading, spacing: ds.spacing.xs) {
                            HStack {
                                Text(Self.dateString(entry.createdAt))
                                    .font(.ds(ds.typography.sizeCaption, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                                    .foregroundStyle(ds.palette.textTertiary)
                                Spacer()
                                Text(Self.timeString(entry.createdAt))
                                    .font(.ds(ds.typography.sizeCaption, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                                    .foregroundStyle(ds.palette.textTertiary)
                            }
                            if let pTitle = entry.promptTitle, !pTitle.isEmpty {
                                Text("Prompt: \(pTitle)")
                                    .font(.ds(ds.typography.sizeCaption, weight: ds.typography.weightMedium, family: ds.typography.familySecondary))
                                    .foregroundStyle(ds.palette.textSecondary)
                            }
                            if let pText = entry.promptText, !pText.isEmpty {
                                Text(pText)
                                    .font(.ds(ds.typography.sizeCaption, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                                    .foregroundStyle(ds.palette.textSecondary)
                            }
                            
                            Spacer(minLength: ds.spacing.md)
                            
                            Text(entry.title)
                                .font(.ds(ds.typography.sizeHeading, weight: ds.typography.weightSemibold, family: ds.typography.familyPrimary))
                                .foregroundStyle(ds.palette.textPrimary)
                            if let snip = entry.snippet, !snip.isEmpty {
                                Text(snip)
                                    .font(.ds(ds.typography.sizeBody, weight: ds.typography.weightRegular, family: ds.typography.familySecondary))
                                    .foregroundStyle(ds.palette.textSecondary)
                            }
                        }
                        .padding(ds.spacing.md)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(ds.palette.backgroundSecondary.opacity(0.6))
                        )
                    }
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            viewModel.delete(entry: entry)
                        } label: { Label("Delete", systemImage: "trash") }
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
        .navigationTitle("All Journals")
        .onAppear { initVM(); viewModel.onAppear() }
    }

    private func initVM() {
        viewModel.configure(journalHelper: JournalDataHelper(local: LocalDataClient(modelContext: modelContext)))
    }
}

private extension AllJournalsRootView {
    static func dateString(_ date: Date) -> String {
        let f = DateFormatter(); f.dateStyle = .medium; f.timeStyle = .none; return f.string(from: date)
    }
    static func timeString(_ date: Date) -> String {
        let f = DateFormatter(); f.dateStyle = .none; f.timeStyle = .short; return f.string(from: date)
    }
}

#Preview {
    AllJournalsRootView()
        .environment(\.designSystem, AppTheme.makeDesignSystem())
}

