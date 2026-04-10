import Foundation
import SwiftData

final class SwiftDataNoteRepository: NoteRepositoryProtocol {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchAll() -> [CleanNote] {
        let descriptor = FetchDescriptor<Note>(
            sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
        )
        let models = (try? modelContext.fetch(descriptor)) ?? []
        return models.map {
            CleanNote(
                id: $0.uuid,
                title: $0.title,
                content: $0.content,
                createdAt: $0.createdAt,
                updatedAt: $0.updatedAt
            )
        }
    }

    func save(_ note: CleanNote) {
        guard let model = findModel(by: note.id) else { return }
        model.title = note.title
        model.content = note.content
        model.updatedAt = .now
        try? modelContext.save()
    }

    func create(title: String, content: String) {
        modelContext.insert(Note(title: title, content: content))
        try? modelContext.save()
    }

    func delete(_ note: CleanNote) {
        guard let model = findModel(by: note.id) else { return }
        modelContext.delete(model)
        try? modelContext.save()
    }

    private func findModel(by uuid: UUID) -> Note? {
        let descriptor = FetchDescriptor<Note>()
        return (try? modelContext.fetch(descriptor))?.first { $0.uuid == uuid }
    }
}
