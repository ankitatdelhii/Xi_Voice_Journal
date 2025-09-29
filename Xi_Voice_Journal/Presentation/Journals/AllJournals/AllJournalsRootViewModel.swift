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
}
