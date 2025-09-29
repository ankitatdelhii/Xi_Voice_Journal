import Foundation
import SwiftData

@MainActor
protocol JournalDataHelperProtocol {
    func fetchToday() throws -> JournalEntry?
    func fetchAll() throws -> [JournalEntry]
    func saveEntry(title: String, snippet: String?, filePath: String?, promptTitle: String?, promptText: String?, transcript: String?) throws
    func delete(_ entry: JournalEntry) throws
}

@MainActor
final class JournalDataHelper: JournalDataHelperProtocol {
    private let local: LocalDataClientProtocol

    init(local: LocalDataClientProtocol) { self.local = local }

    func fetchToday() throws -> JournalEntry? {
        let cal = Calendar.current
        let start = cal.startOfDay(for: Date())
        guard let end = cal.date(byAdding: .day, value: 1, to: start) else { return nil }
        let predicate = #Predicate<JournalEntry> { entry in
            entry.createdAt >= start && entry.createdAt < end
        }
        return try local.fetchFirst(JournalEntry.self, predicate: predicate)
    }

    func fetchAll() throws -> [JournalEntry] {
        try local.fetchAll(JournalEntry.self, predicate: nil, sortBy: [SortDescriptor(\JournalEntry.createdAt, order: .reverse)])
    }

    func saveEntry(title: String, snippet: String?, filePath: String?, promptTitle: String?, promptText: String?, transcript: String?) throws {
        let entry = JournalEntry(title: title, snippet: snippet, filePath: filePath, promptTitle: promptTitle, promptText: promptText, transcript: transcript)
        try local.insert(entry)
    }

    func delete(_ entry: JournalEntry) throws {
        try local.delete(entry)
    }
}
