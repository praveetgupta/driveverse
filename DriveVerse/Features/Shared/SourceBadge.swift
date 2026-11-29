import SwiftUI

struct SourceBadge: View {
    let source: MusicSource

    var body: some View {
        Text(source.displayName)
            .font(.caption.bold())
            .lineLimit(1)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(source == .spotify ? .green.opacity(0.25) : .pink.opacity(0.25),
                        in: Capsule())
    }
}
