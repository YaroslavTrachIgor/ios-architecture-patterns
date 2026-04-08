import Foundation
import SwiftData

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

/// Value-type snapshot used in the state tree. Decoupled from SwiftData.
struct Note: Identifiable, Equatable {
    let id: UUID
    var title: String
    var content: String
    let createdAt: Date
    var updatedAt: Date

    init(id: UUID = UUID(), title: String = "", content: String = "", createdAt: Date = .now, updatedAt: Date = .now) {
        self.id = id
        self.title = title
        self.content = content
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

// MARK: - Mapping

extension NoteModel {
    func toNote() -> Note {
        Note(id: id, title: title, content: content, createdAt: createdAt, updatedAt: updatedAt)
    }

    func apply(_ note: Note) {
        title = note.title
        content = note.content
        updatedAt = note.updatedAt
    }
}
