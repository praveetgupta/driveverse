import Testing
import Foundation
@testable import DriveVerse

@Suite struct TimeFormatTests {
    @Test func zero() {
        #expect(TimeFormat.clock(ms: 0) == "0:00")
    }

    @Test func minutesAndSeconds() {
        #expect(TimeFormat.clock(ms: 67_000) == "1:07")
        #expect(TimeFormat.clock(ms: 59_999) == "0:59")
    }

    @Test func hours() {
        #expect(TimeFormat.clock(ms: 3_723_000) == "1:02:03")
    }

    @Test func negativeClampsToZero() {
        #expect(TimeFormat.clock(ms: -5_000) == "0:00")
    }
}

@Suite struct SetupAdvisorTests {
    @Test func nothingToFix() {
        let issues = SetupAdvisor.issues(appleMusic: .authorized,
                                         liveActivitiesEnabled: true,
                                         frequentUpdatesEnabled: true)
        #expect(issues == [])
    }

    @Test func deniedAppleMusicIsReported() {
        let issues = SetupAdvisor.issues(appleMusic: .denied,
                                         liveActivitiesEnabled: true,
                                         frequentUpdatesEnabled: true)
        #expect(issues == [.appleMusicDenied])
    }

    @Test func activitiesOffIsReported() {
        let issues = SetupAdvisor.issues(appleMusic: .authorized,
                                         liveActivitiesEnabled: false,
                                         frequentUpdatesEnabled: true)
        #expect(issues == [.liveActivitiesOff])
    }

    @Test func frequentUpdatesOffOnlyWhenActivitiesOn() {
        // With activities off entirely, "frequent updates off" would be
        // redundant — the tile can't render at all.
        let issues = SetupAdvisor.issues(appleMusic: .authorized,
                                         liveActivitiesEnabled: false,
                                         frequentUpdatesEnabled: false)
        #expect(issues == [.liveActivitiesOff])
    }

    @Test func frequentUpdatesOffIsReported() {
        let issues = SetupAdvisor.issues(appleMusic: .authorized,
                                         liveActivitiesEnabled: true,
                                         frequentUpdatesEnabled: false)
        #expect(issues == [.frequentUpdatesOff])
    }
}

#if DEBUG
@Suite struct DemoModeTests {
    @Test func demoLyricParses() {
        let lines = LRCParser.parse(DemoMode.lrc)
        #expect(lines.count == 18)
        #expect(lines == lines.sorted { $0.timeMs < $1.timeMs })
    }

    @Test func demoPositionLandsOnExpectedLine() {
        let lines = LRCParser.parse(DemoMode.lrc)
        let position = SyncEngine.position(atMs: 44_000, lines: lines,
                                           durationMs: 208_000, isPlaying: true)
        #expect(position.currentLine == "So roll the windows down and let it in")
    }
}
#endif
