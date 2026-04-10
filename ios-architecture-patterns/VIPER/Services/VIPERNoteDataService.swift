import Foundation
import SwiftData

final class VIPERNoteDataService {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchAll() -> [VIPERNote] {
        let descriptor = FetchDescriptor<Note>(
            sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
        )
        let models = (try? modelContext.fetch(descriptor)) ?? []
        return models.map {
            VIPERNote(
                id: $0.uuid,
                title: $0.title,
                content: $0.content,
                createdAt: $0.createdAt,
                updatedAt: $0.updatedAt
            )
        }
    }

    func create(title: String, content: String) {
        modelContext.insert(Note(title: title, content: content))
        try? modelContext.save()
    }

    func update(_ entity: VIPERNote) {
        guard let model = findModel(by: entity.id) else { return }
        model.title = entity.title
        model.content = entity.content
        model.updatedAt = .now
        try? modelContext.save()
    }

    func delete(_ entity: VIPERNote) {
        guard let model = findModel(by: entity.id) else { return }
        modelContext.delete(model)
        try? modelContext.save()
    }

    private func findModel(by uuid: UUID) -> Note? {
        let descriptor = FetchDescriptor<Note>()
        return (try? modelContext.fetch(descriptor))?.first { $0.uuid == uuid }
    }
}
