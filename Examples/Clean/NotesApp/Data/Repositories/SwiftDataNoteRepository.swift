import Foundation
import SwiftData

/// Concrete repository backed by SwiftData.
/// Translates between `NoteModel` (persistence) and `NoteEntity` (domain).
final class SwiftDataNoteRepository: NoteRepositoryProtocol {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchAll(sortedBy keyPath: KeyPath<NoteEntity, Date>, ascending: Bool) throws -> [NoteEntity] {
        let order: SortOrder = ascending ? .forward : .reverse
        let descriptor = FetchDescriptor<NoteModel>(
            sortBy: [SortDescriptor(\.updatedAt, order: order)]
        )
        return try modelContext.fetch(descriptor).map { $0.toEntity() }
    }

    func add(_ entity: NoteEntity) throws {
        let model = NoteModel(entity: entity)
        modelContext.insert(model)
        try modelContext.save()
    }

    func update(_ entity: NoteEntity) throws {
        let predicate = #Predicate<NoteModel> { $0.id == entity.id }
        var descriptor = FetchDescriptor(predicate: predicate)
        descriptor.fetchLimit = 1

        guard let model = try modelContext.fetch(descriptor).first else {
            throw RepositoryError.notFound(entity.id)
        }
        model.apply(entity)
        try modelContext.save()
    }

    func delete(id: UUID) throws {
        let predicate = #Predicate<NoteModel> { $0.id == id }
        var descriptor = FetchDescriptor(predicate: predicate)
        descriptor.fetchLimit = 1

        guard let model = try modelContext.fetch(descriptor).first else {
            throw RepositoryError.notFound(id)
        }
        modelContext.delete(model)
        try modelContext.save()
    }
}

enum RepositoryError: LocalizedError {
    case notFound(UUID)

    var errorDescription: String? {
        switch self {
        case .notFound(let id):
            return "Note with id \(id) not found."
        }
    }
}
