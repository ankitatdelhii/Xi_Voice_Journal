import Foundation
import SwiftData

// Protocol-first generic LocalDataClient for SwiftData CRUD operations.
@MainActor
protocol LocalDataClientProtocol {
    func fetchFirst<T: PersistentModel>(_ type: T.Type, predicate: Predicate<T>?) throws -> T?
    func fetchAll<T: PersistentModel>(_ type: T.Type, predicate: Predicate<T>?, sortBy: [SortDescriptor<T>]) throws -> [T]
    func insert<T: PersistentModel>(_ model: T) throws
    func delete<T: PersistentModel>(_ model: T) throws
    func deleteAll<T: PersistentModel>(_ type: T.Type, predicate: Predicate<T>?) throws
    func saveIfNeeded() throws
}

@MainActor
final class LocalDataClient: LocalDataClientProtocol {
    private let context: ModelContext

    init(modelContext: ModelContext) {
        self.context = modelContext
    }

    func fetchFirst<T: PersistentModel>(_ type: T.Type, predicate: Predicate<T>? = nil) throws -> T? {
        var descriptor = FetchDescriptor<T>(predicate: predicate)
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    func fetchAll<T: PersistentModel>(_ type: T.Type, predicate: Predicate<T>? = nil, sortBy: [SortDescriptor<T>] = []) throws -> [T] {
        let descriptor = FetchDescriptor<T>(predicate: predicate, sortBy: sortBy)
        return try context.fetch(descriptor)
    }

    func insert<T: PersistentModel>(_ model: T) throws {
        context.insert(model)
        try saveIfNeeded()
    }

    func delete<T: PersistentModel>(_ model: T) throws {
        context.delete(model)
        try saveIfNeeded()
    }

    func deleteAll<T: PersistentModel>(_ type: T.Type, predicate: Predicate<T>? = nil) throws {
        let all = try fetchAll(type, predicate: predicate)
        for obj in all { context.delete(obj) }
        try saveIfNeeded()
    }

    func saveIfNeeded() throws {
        if context.hasChanges { try context.save() }
    }
}

