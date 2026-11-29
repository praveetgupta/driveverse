import SwiftUI
#if os(iOS)
import UIKit
#endif

struct HomeView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        NavigationStack {
            ZStack {
                NightBackground()
                ScrollView {
                    VStack(spacing: 16) {
                        HeroCard()
                        DriveModeCard()
                        SourcesCard()
                        SetupCard()
                        if let message = model.errorMessage {
                            ErrorBanner(message: message) {
                                model.errorMessage = nil
                            }
                        }
                    }
                    .padding()
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("DriveVerse")
            .toolbar {
                NavigationLink {
                    SettingsView()
                } label: {
                    Image(systemName: "gearshape")
                }
            }
        }
        .task { model.start() }
    }
}

// MARK: - Drive Mode

private struct DriveModeCard: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var icon: some View {
        ZStack {
            Circle().fill(Night.softViolet.opacity(0.2))
            Image(systemName: "car.fill")
                .foregroundStyle(Night.softViolet)
        }
        .frame(width: 36, height: 36)
    }

    private var modeToggle: some View {
        Toggle(isOn: $model.driveMode) {
            Text("Drive Mode").font(.headline)
        }
        .tint(Night.violet)
    }

    private var description: some View {
        Text(model.driveMode
             ? "On — lyrics stay live in the background. Turn it off when you leave the car."
             : "Keeps lyrics updating on CarPlay and the lock screen while the phone is locked. Uses extra battery.")
            .font(.footnote)
            .foregroundStyle(.secondary)
    }

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .top, spacing: 12) {
                        icon
                        modeToggle
                    }
                    description
                }
            } else {
                HStack(alignment: .top, spacing: 12) {
                    icon

                    VStack(alignment: .leading, spacing: 6) {
                        modeToggle
                        description
                    }
                }
            }
        }
        .nightCard()
    }
}

// MARK: - Sources

private struct SourcesCard: View {
    @EnvironmentObject private var model: AppModel
    @State private var connecting = false

    var body: some View {
        VStack(spacing: 0) {
            appleMusicRow
            Divider().overlay(Color.white.opacity(0.08))
            spotifyRow
        }
        .nightCard()
    }

    private var appleMusicRow: some View {
        HStack(spacing: 12) {
            Image(systemName: "applelogo")
                .foregroundStyle(Night.softViolet)
                .frame(width: 24)
            Text("Apple Music")
            Spacer()
            switch model.appleMusicAuth {
            case .authorized:
                Label("Ready", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                    .font(.subheadline)
            case .unknown:
                Text("Waiting for permission")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            case .denied:
                Text("Access off")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                OpenSettingsButton()
            }
        }
        .padding(.vertical, 10)
    }

    private var spotifyRow: some View {
        HStack(spacing: 12) {
            Image(systemName: "music.note.tv")
                .foregroundStyle(Night.softViolet)
                .frame(width: 24)
            Text("Spotify")
            Spacer()
            if !model.spotifyAuth.hasClientID {
                Text("Add a client ID to enable (see README)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else if model.spotifyNeedsReconnect {
                Text("Session expired")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                connectButton(title: "Reconnect")
            } else if model.spotifyConnected {
                Label("Connected", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                    .font(.subheadline)
            } else {
                connectButton(title: "Connect")
            }
        }
        .padding(.vertical, 10)
    }

    private func connectButton(title: String) -> some View {
        Button(title) {
#if os(iOS)
            connecting = true
            Task {
                await model.connectSpotify()
                connecting = false
            }
#endif
        }
        .disabled(connecting)
    }
}

// MARK: - Setup

/// Only rendered when SetupAdvisor finds something that would stop the
/// pipeline. A denied Apple Music grant already shows in the Sources card,
/// so the card itself lists only the Live Activity issues.
private struct SetupCard: View {
    @EnvironmentObject private var model: AppModel

    private var issues: [SetupIssue] {
        SetupAdvisor.issues(
            appleMusic: model.appleMusicAuth,
            liveActivitiesEnabled: model.liveActivitiesEnabled,
            frequentUpdatesEnabled: model.frequentUpdatesEnabled
        ).filter { $0 != .appleMusicDenied }
    }

    var body: some View {
        if !issues.isEmpty {
            VStack(alignment: .leading, spacing: 14) {
                Label("Setup", systemImage: "checklist")
                    .font(.headline)
                ForEach(issues, id: \.self) { issue in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(title(for: issue))
                        Text(consequence(for: issue))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        OpenSettingsButton()
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .nightCard()
        }
    }

    private func title(for issue: SetupIssue) -> String {
        switch issue {
        case .liveActivitiesOff: return "Live Activities are off"
        case .frequentUpdatesOff: return "More Frequent Updates is off"
        case .appleMusicDenied: return "Apple Music access is off"
        }
    }

    private func consequence(for issue: SetupIssue) -> String {
        switch issue {
        case .liveActivitiesOff:
            return "Lyrics can't appear on the lock screen or CarPlay until Live Activities are allowed for DriveVerse."
        case .frequentUpdatesOff:
            return "Lyrics freeze after about a minute in the background unless Settings → DriveVerse → Live Activities → More Frequent Updates is on."
        case .appleMusicDenied:
            return "DriveVerse can't see what's playing in Apple Music."
        }
    }
}

/// Shared "jump straight to DriveVerse's page in Settings" button.
struct OpenSettingsButton: View {
    var body: some View {
        Button("Open Settings") {
#if os(iOS)
            if let url = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url)
            }
#endif
        }
        .font(.footnote.bold())
    }
}

// MARK: - Error banner

private struct ErrorBanner: View {
    let message: String
    let dismiss: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "xmark.octagon")
                .foregroundStyle(.orange)
            Text(message)
                .font(.footnote)
            Spacer()
            Button(action: dismiss) {
                Image(systemName: "xmark")
                    .foregroundStyle(.secondary)
            }
            .accessibilityLabel("Dismiss")
        }
        .nightCard()
    }
}
