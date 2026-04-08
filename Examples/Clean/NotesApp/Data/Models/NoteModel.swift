import Foundation
import SwiftData

/// SwiftData persistence model. This is the Data layer's representation of a Note.
/// It maps to/from the domain `NoteEntity` via the extension below.
@Model
final class NoteModel {
    var id: UUID
    var title: String
    var content: String
    var createdAt: Date
    var updatedAt: Date

    init(id: UUID = UUID(), title: String = "", content: String = "", createdAt: Date = .now, updatedAt: Date = .now) {
        self.id = id
        self.title = title
        self.content = content
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

// MARK: - Domain Mapping

extension NoteModel {
    func toEntity() -> NoteEntity {
        NoteEntity(
            id: id,
            title: title,
            content: content,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }

    func apply(_ entity: NoteEntity) {
        title = entity.title
        content = entity.content
        updatedAt = entity.updatedAt
    }

    convenience init(entity: NoteEntity) {
        self.init(
            id: entity.id,
            title: entity.title,
            content: entity.content,
            createdAt: entity.createdAt,
            updatedAt: entity.updatedAt
        )
    }
}
