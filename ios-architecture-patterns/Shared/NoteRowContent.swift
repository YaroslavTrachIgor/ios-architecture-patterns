import SwiftUI

struct NoteRowContent: View {
    let title: String
    let content: String
    let date: Date

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title.isEmpty ? "Untitled" : title)
                .font(.headline)
                .lineLimit(1)
            Text(content.isEmpty ? "No content" : content)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            Text(date, style: .relative)
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 2)
    }
}
