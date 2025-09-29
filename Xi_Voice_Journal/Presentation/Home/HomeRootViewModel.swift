import SwiftUI
import SwiftData
import Combine

@MainActor
protocol HomeRootViewModeling: ObservableObject {
    var greetingName: String { get }
    var subtitle: String { get }
    var todayTitle: String? { get }
    var todaySnippet: String? { get }
    var hasToday: Bool { get }
    var quote: String { get }

    func onAppear()
}

@MainActor
final class HomeRootViewModel: HomeRootViewModeling {
    @Published private(set) var greetingName: String = "there"
    @Published private(set) var subtitle: String = "Have a wonderful day!"
    @Published private(set) var todayTitle: String?
    @Published private(set) var todaySnippet: String?
    @Published private(set) var todayFilePath: String?
    @Published private(set) var hasToday: Bool = false
    @Published private(set) var quote: String = ""

    private var nameHelper: NameDataHelperProtocol?
    private var journalHelper: JournalDataHelperProtocol?

    init() {}

    func configure(nameHelper: NameDataHelperProtocol, journalHelper: JournalDataHelperProtocol) {
        self.nameHelper = nameHelper
        self.journalHelper = journalHelper
    }

    func onAppear() {
        if let helper = nameHelper {
            do {
                if let value = try helper.loadExistingName(), !value.isEmpty {
                    greetingName = value
                }
            } catch { }
        }
        if let helper = journalHelper {
            do {
            if let entry = try helper.fetchToday() {
                hasToday = true
                todayTitle = entry.title
                todaySnippet = entry.snippet
                todayFilePath = entry.filePath
            } else {
                hasToday = false
                todayTitle = nil
                todaySnippet = nil
                todayFilePath = nil
            }
        } catch {
            hasToday = false
            todayTitle = nil
            todaySnippet = nil
            todayFilePath = nil
        }
        }
        quote = Self.randomQuote()
    }

    private static func randomQuote() -> String {
        let quotes = [
            "Small steps every day lead to big changes.",
            "Your voice matters. Capture the moment.",
            "Clarity comes from expression, not from thought alone.",
            "One thought today can unlock a better tomorrow.",
            "Be kind to your mind. Journal it out.",
        ]
        let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
        return quotes[day % quotes.count]
    }
}
