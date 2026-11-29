import Foundation

enum SetupIssue: Equatable {
    case appleMusicDenied
    case liveActivitiesOff
    case frequentUpdatesOff
}

/// Decides whether the Home setup card has anything to say, purely from the
/// current permission flags — keeps the view a dumb renderer.
enum SetupAdvisor {
    static func issues(appleMusic: MediaAuthStatus,
                       liveActivitiesEnabled: Bool,
                       frequentUpdatesEnabled: Bool) -> [SetupIssue] {
        var found: [SetupIssue] = []
        if appleMusic == .denied {
            found.append(.appleMusicDenied)
        }
        if !liveActivitiesEnabled {
            found.append(.liveActivitiesOff)
        } else if !frequentUpdatesEnabled {
            // Without the frequent-updates grant the frequent-updates
            // Info.plist key is inert: ActivityKit's standard budget
            // silently freezes the tile about a minute after the app
            // backgrounds, even though Activity.update keeps firing.
            found.append(.frequentUpdatesOff)
        }
        return found
    }
}
