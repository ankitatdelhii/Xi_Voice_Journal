import SwiftUI
import SwiftData
import Combine

@MainActor
protocol AllJournalsRootViewModeling: ObservableObject {
    var items: [JournalEntry] { get }
    func onAppear()
}

@MainActor
final class AllJournalsRootViewModel: AllJournalsRootViewModeling {
    @Published private(set) var items: [JournalEntry] = []
    private var journalHelper: JournalDataHelperProtocol?

    init(journalHelper: JournalDataHelperProtocol? = nil) { self.journalHelper = journalHelper }

    func configure(journalHelper: JournalDataHelperProtocol) { self.journalHelper = journalHelper }

    func onAppear() {
        if let helper = journalHelper, let all = try? helper.fetchAll() { items = all }
    }

    func delete(entry: JournalEntry) {
        guard let helper = journalHelper else { return }
        if let idx = items.firstIndex(where: { $0.id == entry.id }) { items.remove(at: idx) }
        try? helper.delete(entry)
    }
}
