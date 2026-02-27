import AppKit
import SwiftUI

struct ClipboardHistoryView: View {
    var manager: ClipboardManager
    var onDismiss: () -> Void
    var onSelect: (ClipboardItem) -> Void

    @State private var hoveredItemID: UUID?

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Image(systemName: "doc.on.clipboard")
                    .foregroundStyle(.secondary)
                Text("ReBring")
                    .font(.headline)
                Spacer()
                if !manager.items.isEmpty {
                    Button(action: {
                        NSSound(named: "Funk")?.play()
                        manager.items.removeAll()
                    }) {
                        Image(systemName: "trash")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .help("Clear history")
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            Divider()

            if manager.items.isEmpty {
                Spacer()
                VStack(spacing: 8) {
                    Image(systemName: "clipboard")
                        .font(.system(size: 32))
                        .foregroundStyle(.tertiary)
                    Text("No clipboard history yet")
                        .foregroundStyle(.secondary)
                    Text("Copy some text to get started")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 2) {
                        ForEach(Array(manager.items.enumerated()), id: \.element.id) { index, item in
                            ClipboardItemRow(
                                item: item,
                                index: index + 1,
                                isHovered: hoveredItemID == item.id
                            )
                            .onTapGesture {
                                onSelect(item)
                            }
                            .onHover { isHovered in
                                hoveredItemID = isHovered ? item.id : nil
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.primary.opacity(0.1), lineWidth: 1)
        )
    }
}

struct ClipboardItemRow: View {
    let item: ClipboardItem
    let index: Int
    let isHovered: Bool

    var body: some View {
        HStack(spacing: 12) {
            Text("\(index)")
                .font(.caption2.monospaced())
                .foregroundStyle(.tertiary)
                .frame(width: 16)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.preview)
                    .font(.body)
                    .lineLimit(2)
                    .truncationMode(.tail)
                Text(item.formattedTimestamp)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }

            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(isHovered ? Color.accentColor.opacity(0.15) : Color.clear)
        )
        .contentShape(Rectangle())
        .padding(.horizontal, 8)
    }
}
