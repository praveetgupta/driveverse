import Foundation
import SwiftUI

/// In-app version of the README's CarPlay automation section — the three
/// Shortcuts steps, what the tile shows while idle, and why Drive Mode
/// needs location in the first place.
struct DriveModeGuideView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        step(number: 1,
                             "Open the **Shortcuts** app → **Automation** → **+**.")
                        step(number: 2,
                             "Pick **CarPlay** → **Connects** → **Run Immediately** → add the **Start Drive Mode** action.")
                        step(number: 3,
                             "Make a second one: **CarPlay** → **Disconnects** → **Run Immediately** → **Stop Drive Mode**.")
                    }
                    .padding(.vertical, 4)
                } label: {
                    Label("Turn it on automatically when you get in", systemImage: "car")
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("What it looks like")
                        .font(.headline)
                    Text("Getting in the car starts DriveVerse in the background and puts up the lyrics tile on its own — it shows “♪ Waiting for music…” until you press play. Leaving the car shuts everything down so nothing keeps running in the background.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Why Drive Mode needs location")
                        .font(.headline)
                    Text("iOS freezes apps a few seconds after the phone locks, which would freeze the lyrics too. Drive Mode stays alive with a very low-power background location session — the same approach navigation apps use. Positions are thrown away instantly and never stored or sent anywhere.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("Why not the old “play silent audio” trick? iOS specifically blocks Live Activity updates from apps whose only background reason is playing audio. The location session is the one that actually lets lyrics keep updating.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("The \"Always\" permission")
                        .font(.headline)
                    Text("The automation needs Drive Mode to start without opening the app, which needs location access set to **Always**. Without it, the automation fires but the session can't start in the background. Plain Drive Mode only needs **While Using**.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .scrollContentBackground(.hidden)
        .background { NightBackground() }
        .navigationTitle("Drive Mode")
#if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
#endif
    }

    private func markdown(_ text: String) -> AttributedString {
        (try? AttributedString(markdown: text)) ?? AttributedString(text)
    }

    private func step(number: Int, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text("\(number)")
                .font(.subheadline.bold())
                .foregroundStyle(Night.softViolet)
                .frame(width: 20)
            Text(markdown(text))
                .font(.subheadline)
        }
    }
}
