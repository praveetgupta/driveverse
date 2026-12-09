# DriveVerse design notes

DriveVerse is a personal iOS app that shows time-synced lyrics for whatever is playing in Apple Music or Spotify. On iOS 26 the Live Activity is also mirrored onto the CarPlay screen.

These notes record the constraints and decisions behind the implementation. The README is the setup and usage guide; this file is for people changing the code. If the two disagree, trust the code and update the notes.

---

## 1. Product summary

The user keeps playing music in the Apple Music or Spotify app. DriveVerse observes the current track and playback position, fetches synced lyrics from LRCLIB, and shows the current and next lines in a Live Activity on the lock screen, Dynamic Island, and CarPlay. The app also has a full-screen lyrics view for passengers or parked use.

DriveVerse is not a CarPlay app. It does not use a CarPlay entitlement or CPTemplate APIs; the Live Activity is the CarPlay surface.

---

## 2. Constraints

1. **No audio playback.** DriveVerse observes playback from other apps and never plays music itself.
2. **Apple Music detection** uses MediaPlayer: `MPMusicPlayerController.systemMusicPlayer`, `nowPlayingItem`, `currentPlaybackTime`, playback notifications, and media-library authorization. MusicKit developer tokens are not needed.
3. **Spotify detection** uses the Spotify Web API with Authorization Code Flow and PKCE. The app polls `GET /v1/me/player/currently-playing` with the scopes `user-read-currently-playing` and `user-read-playback-state`.
4. **Lyrics** come from LRCLIB, preferring `/api/get` and falling back to `/api/search`. Synced LRC lyrics are preferred; plain lyrics can be displayed without highlighting. Instrumental and missing-lyrics states are handled separately.
5. **Copyright and caching.** LRCLIB is suitable for this personal, self-built project, but not for an App Store distribution without a licensed lyrics provider. Lyrics are cached only locally and for no more than 30 days.
6. **Live Activity updates** are local ActivityKit updates. The content state stays small: current line, next line, progress, source, and playback state. There are no push-based updates.
7. Minimum deployment target is iOS 26. The app uses SwiftUI and first-party frameworks only.
8. The Spotify client ID is read from the gitignored `Secrets.plist`; `Secrets.example.plist` documents the expected shape.

---

## 3. Project layout

```
driveverse/
├── DESIGN.md
├── README.md
├── DriveVerse.xcodeproj
├── DriveVerse/
│   ├── App/
│   ├── Core/
│   │   ├── NowPlaying/
│   │   ├── Lyrics/
│   │   ├── Sync/
│   │   ├── Auth/
│   │   ├── Setup/
│   │   ├── Format/
│   │   └── KeepAlive/
│   ├── LiveActivity/
│   ├── Features/
│   └── Resources/
├── DriveVerseWidgets/
└── DriveVerseTests/
```

The Xcode project is generated from `project.yml` with XcodeGen, but the generated project is checked in so contributors do not need XcodeGen for normal work. `Package.swift` exists so core logic can be tested outside the app target.

---

## 4. Core design

### 4.1 Now-playing state

Each source emits a common `NowPlayingState`: title, artist, album, duration, position, playback state, source, and capture time. `capturedAt` matters because the sync engine extrapolates position between updates.

### 4.2 AppleMusicSource

`AppleMusicSource` subscribes to MediaPlayer playback notifications and uses a one-second timer while playing. It emits `nil` when Apple Music has no now-playing item, allowing Spotify to become the active source.

### 4.3 SpotifySource

`SpotifySource` polls `currently-playing` every five seconds while Spotify is active and every fifteen seconds while idle-probing. It parses progress, playback state, track metadata, and duration. A 401 refreshes the token; a refresh failure surfaces a reconnect state; a 429 respects `Retry-After`.

### 4.4 Source arbitration

Automatic arbitration is simple: if Apple Music is playing it wins because it is local and exact; otherwise a playing Spotify track wins. If neither is playing, the last known track is kept and marked paused. The user can pin either source in Settings.

### 4.5 Sync engine

The sync engine extrapolates `positionMs + (now - capturedAt)` while playing and ticks twice per second. It binary-searches parsed LRC timestamps for the current line, exposes current and next lines, and treats a position jump greater than two seconds as a seek.

### 4.6 LRC parsing

`LRCParser` handles multiple timestamp tags on one line, metadata tags, offsets, out-of-order timestamps, and empty lines. It returns timestamped lyric lines sorted by time.

### 4.7 Lyrics lookup and matching

Titles and artists are normalized before querying LRCLIB: lowercase, no parenthetical suffixes, no remix/edit suffixes, and no featured-artist clauses. The lookup chain is `/api/get` with album, then `/api/get` without album, then `/api/search` with duration and normalized-title matching. Cached hits last 30 days; misses are retried after a day.

---

## 5. Live Activity

`LyricsAttributes` stores fixed track metadata. `ContentState` stores the mutable line, next line, progress, and playback state.

The activity starts when a track with lyrics begins and ends shortly after playback stops or the app terminates. `Activity.update` is called only when the line index changes, playback flips, or the track changes — not on every sync-engine tick. This keeps a typical song to dozens of local updates rather than hundreds.

The lock-screen layout uses the current line prominently and the next line dimmed. Dynamic Island compact and expanded presentations follow the same content hierarchy. CarPlay uses the system-provided Live Activity mirroring, so small-size legibility matters more than adding a separate CarPlay implementation.

---

## 6. Drive Mode and background execution

iOS suspends the app shortly after it leaves the foreground, which stops polling and local Live Activity updates. Drive Mode is the explicit, user-controlled exception.

The current implementation uses a low-power background location session rather than the earlier silent-audio approach. iOS blocks Live Activity updates from apps whose only background reason is audio playback, while a location session permits the same kind of background execution navigation apps use. The session requests very coarse fixes; positions are discarded immediately and never stored or transmitted.

This is appropriate for a personally sideloaded build, not for App Store review. It also uses battery, so Drive Mode remains opt-in and the app exposes Shortcuts actions that can turn it on when CarPlay connects and off when CarPlay disconnects.

---

## 7. Implementation checklist

The main regression points to preserve are:

- LRC parsing: multiple tags, offsets, unsorted input, seek snapping, and extrapolation.
- LRCLIB behavior: album fallback, search fallback, instrumental tracks, missing lyrics, and cache expiry.
- Spotify auth: PKCE generation, token refresh, response parsing, and rate-limit handling.
- Source arbitration: Apple Music priority, Spotify fallback, source pinning, and paused-state carry-over.
- Live Activity policy: updates on line/state changes only, never on timer ticks.
- Romanization: non-Latin lyrics are transliterated on-device.
- Drive Mode: background execution stays opt-in, and location fixes are not retained.

---

## 8. Non-goals

- CarPlay framework code, CPTemplates, or CarPlay entitlements.
- MusicKit developer-token playback detection.
- Music playback, previews, or streams.
- Lyrics scraped from Genius, Musixmatch, or similar services.
- Push-updated Live Activities.
- Accounts, analytics, or a backend.
