import Foundation
import SwiftData

@Model
final class JournalEntry {
    var id: UUID
    var createdAt: Date
    var title: String
    var snippet: String?
    var filePath: String?
    var promptTitle: String?
    var promptText: String?
    var transcript: String?

    init(id: UUID = UUID(), createdAt: Date = Date(), title: String, snippet: String? = nil, filePath: String? = nil, promptTitle: String? = nil, promptText: String? = nil, transcript: String? = nil) {
        self.id = id
        self.createdAt = createdAt
        self.title = title
        self.snippet = snippet
        self.filePath = filePath
        self.promptTitle = promptTitle
        self.promptText = promptText
        self.transcript = transcript
    }
}
