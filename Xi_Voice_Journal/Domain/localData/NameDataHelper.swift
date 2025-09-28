import Foundation
import SwiftData

// Protocol-first helper focused on name persistence semantics.
@MainActor
protocol NameDataHelperProtocol {
    func saveOrReplaceName(_ name: String) throws
    func loadExistingName() throws -> String?
}

@MainActor
final class NameDataHelper: NameDataHelperProtocol {
    private let localData: LocalDataClientProtocol

    init(localData: LocalDataClientProtocol) {
        self.localData = localData
    }

    func saveOrReplaceName(_ name: String) throws {
        // Single-profile semantics: update if exists, else insert
        if let existing = try localData.fetchFirst(UserProfile.self, predicate: nil) {
            existing.name = name
            try localData.saveIfNeeded()
        } else {
            let profile = UserProfile(name: name)
            try localData.insert(profile)
        }
    }

    func loadExistingName() throws -> String? {
        try localData.fetchFirst(UserProfile.self, predicate: nil)?.name
    }
}

