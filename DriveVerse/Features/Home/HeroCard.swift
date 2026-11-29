import SwiftUI

/// The now-playing hero: gradient card, tap anywhere to open full lyrics.
struct HeroCard: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        NavigationLink {
            LyricsScreen()
        } label: {
            cardBody
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .background(
                    LinearGradient(colors: [Night.indigo, Night.violet],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 26, style: .continuous)
                )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var cardBody: some View {
        if let state = model.nowPlaying {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    SourceBadge(source: state.source)
                    Spacer()
                    PlayingIndicator(isPlaying: state.isPlaying)
                }

                Text(state.title)
                    .font(.title2.bold())
                    .lineLimit(2)
                Text(state.artist)
                    .foregroundStyle(.white.opacity(0.75))

                lyricArea

                if let durationMs = state.durationMs, let position = model.position {
                    VStack(spacing: 4) {
                        ProgressView(value: position.trackProgress)
                            .tint(.white.opacity(0.9))
                        HStack {
                            Text(TimeFormat.clock(ms: position.positionMs))
                            Spacer()
                            Text(TimeFormat.clock(ms: durationMs))
                        }
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(.white.opacity(0.75))
                    }
                }

                HStack {
                    Spacer()
                    Text("Full lyrics ›")
                        .font(.caption.bold())
                        .foregroundStyle(.white.opacity(0.85))
                }
            }
        } else {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "music.note")
                        .font(.title3)
                    Spacer()
                    PlayingIndicator(isPlaying: false)
                }
                Text("Nothing playing")
                    .font(.title2.bold())
                Text("Start a song in Apple Music or Spotify — DriveVerse picks it up automatically.")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.75))
            }
        }
    }

    @ViewBuilder
    private var lyricArea: some View {
        switch model.lyricsState {
        case .idle:
            Text("Play a song and lyrics show up here")
                .foregroundStyle(.white.opacity(0.6))
        case .loading:
            Text("Finding lyrics…")
                .foregroundStyle(.white.opacity(0.6))
        case .synced:
            let accessibility = dynamicTypeSize.isAccessibilitySize
            Text("♪ " + (model.position?.currentLine ?? ""))
                .font(.title3.weight(.semibold))
                .lineLimit(accessibility ? 3 : 2)
            if let next = model.position?.nextLine {
                Text(next)
                    .foregroundStyle(.white.opacity(0.6))
                    .lineLimit(accessibility ? 2 : 1)
            }
        case .plain:
            Text("Lyrics available (not synced)")
                .foregroundStyle(.white.opacity(0.6))
        case .instrumental:
            Text("Instrumental")
                .foregroundStyle(.white.opacity(0.6))
        case .notFound:
            Text("No lyrics found")
                .foregroundStyle(.white.opacity(0.6))
        case .failed:
            Text("Couldn't load lyrics")
                .foregroundStyle(.white.opacity(0.6))
        }
    }
}

/// Three little equaliser bars: bouncing while audio plays, held still when
/// paused or whenever the system asks for less motion.
private struct PlayingIndicator: View {
    let isPlaying: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var animate = false

    private var moving: Bool { isPlaying && !reduceMotion }
    private let resting: [CGFloat] = [10, 6, 12]
    private let bouncing: [CGFloat] = [6, 12, 8]

    var body: some View {
        HStack(alignment: .bottom, spacing: 3) {
            ForEach(0..<3, id: \.self) { i in
                Capsule()
                    .fill(.white.opacity(0.85))
                    .frame(width: 3, height: moving && animate ? bouncing[i] : resting[i])
            }
        }
        .frame(height: 14, alignment: .bottom)
        .accessibilityHidden(true)
        .onAppear { animate = true }
        .animation(moving ? .easeInOut(duration: 0.55).repeatForever(autoreverses: true) : nil,
                   value: animate)
        .animation(moving ? .easeInOut(duration: 0.55).repeatForever(autoreverses: true) : nil,
                   value: moving)
    }
}
