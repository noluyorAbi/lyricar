import Foundation
import LyricsKit

/// Stand-in for Spotify, used by the guest demo and by `-LyricarDemo`.
/// It fakes only the playback clock. Guest mode and Release always play `DemoSong`,
/// an invented song served offline. Debug can also play "Midnight City" with real
/// LRCLIB lyrics when `-LyricarDemo` is passed without `-LyricarDemoSong`.
///
/// `-LyricarDemoStart <seconds>` sets where the fake track starts.
final class DemoSource: NowPlayingSource, PlayerControlling, @unchecked Sendable {
    /// Wall-clock moment the fake track was at 0 ms; commands move it like Spotify would.
    private var started = Date().addingTimeInterval(-(Double(UserDefaults.standard.string(forKey: "LyricarDemoStart") ?? "") ?? 34))
    private var pausedAt: Int?
    let track = DemoSource.playsSong ? DemoSong.track : SpotifyTrack(
        id: "demo-midnight-city",
        name: "Midnight City",
        artists: ["M83"],
        album: "Midnight City",
        artworkURL: nil,
        durationMs: 241_000
    )

    static let guestDefaultsKey = "LyricarGuestDemo"

    static var isRequested: Bool { ProcessInfo.processInfo.arguments.contains("-LyricarDemo") }
    static var isGuestPersisted: Bool { UserDefaults.standard.bool(forKey: guestDefaultsKey) }
    static var isActive: Bool { isRequested || isGuestPersisted }

    /// Invented song, offline. Release guest mode always uses it so published media
    /// and App Review never depend on third-party lyrics or a Spotify login.
    static var playsSong: Bool {
        #if DEBUG
        if isGuestPersisted { return true }
        return isRequested && ProcessInfo.processInfo.arguments.contains("-LyricarDemoSong")
        #else
        return isActive
        #endif
    }

    static func persistGuest(_ on: Bool) {
        UserDefaults.standard.set(on, forKey: guestDefaultsKey)
    }

    func currentlyPlaying() async throws -> NowPlaying? {
        let now = Date()
        let progress = pausedAt ?? Int(now.timeIntervalSince(started) * 1000) % track.durationMs
        let sample = PlaybackSample(trackID: track.id, progressMs: progress, durationMs: track.durationMs,
                                    isPlaying: pausedAt == nil, sampledAt: now)
        return NowPlaying(track: track, sample: sample, rttMs: 0)
    }

    func send(_ command: PlayerCommand) async throws {
        NSLog("LYRICAR-DEMO received %@", String(describing: command))
        let now = Date()
        let position = pausedAt ?? Int(now.timeIntervalSince(started) * 1000) % track.durationMs
        switch command {
        case .seek(let ms):
            if pausedAt != nil { pausedAt = ms } else { started = now.addingTimeInterval(-Double(ms) / 1000) }
        case .pause:
            pausedAt = position
        case .play:
            if let paused = pausedAt { started = now.addingTimeInterval(-Double(paused) / 1000) }
            pausedAt = nil
        case .next, .previous:
            started = now
            pausedAt = nil
        }
    }
}
