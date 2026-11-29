#if DEBUG
import Foundation

/// Launch with `-DriveVerseDemo` to run the full pipeline on a fixed track —
/// screenshots, UI review and device demos without Apple Music, Spotify or a
/// permission prompt. Debug-only: release builds carry none of this.
enum DemoMode {
    static let isEnabled = ProcessInfo.processInfo.arguments.contains("-DriveVerseDemo")

    /// Placeholder lyric written for this app — not a real song. Roughly the
    /// shape of a mid-tempo track: 18 lines, 5.5 s apart, over ~100 s.
    static let lrc = """
[00:08.00]Streetlights blur to ribbons on the glass
[00:13.50]Radio low, the city sliding past
[00:19.00]Every green light feels like it was planned
[00:24.50]Steering wheel is warm beneath my hand
[00:30.00]We don't need a map to know the way
[00:35.50]Just a song that says what we can't say
[00:41.00]So roll the windows down and let it in
[00:46.50]Sing it like the night will never end
[00:52.00]Neon mile, carry me home
[00:57.50]Every word is one I've always known
[01:03.00]Neon mile, don't let it fade
[01:08.50]Play it back the way the moment played
[01:14.00]Dashboard glow and nowhere left to be
[01:19.50]You and the road and the chorus and me
[01:25.00]Count the exits, let them all go by
[01:30.50]One more verse before we say goodnight
[01:36.00]Neon mile, carry me home
[01:41.50]Every word is one I've always known
"""

    static func state(now: Date) -> NowPlayingState {
        NowPlayingState(
            title: "Neon Mile",
            artist: "DriveVerse Demo",
            album: nil,
            durationMs: 208_000,
            positionMs: 44_000,
            isPlaying: true,
            source: .appleMusic,
            capturedAt: now
        )
    }
}
#endif
