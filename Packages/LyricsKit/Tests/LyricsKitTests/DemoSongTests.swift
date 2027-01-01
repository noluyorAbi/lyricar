import Foundation
import Testing
@testable import LyricsKit

/// The invented demo song stands in for a real track in screenshots and recordings,
/// so it has to behave like real LRCLIB data on every surface.
@Suite struct DemoSongTests {
    @Test func parsesAsSortedLineSyncedLyricsInsideTheTrack() {
        let document = LRCParser.parse(DemoSong.lrc, provider: "LRCLIB")
        #expect(document.syncType == .lineSynced)
        let starts = document.lines.map(\.startMs)
        #expect(starts == starts.sorted())
        #expect(starts.allSatisfy { $0 < DemoSong.track.durationMs })
        // Enough sung lines for the karaoke sheet and CarPlay list, plus instrumental gaps.
        #expect(document.lines.filter { !$0.isInstrumental }.count >= 16)
        #expect(document.lines.contains { $0.isInstrumental })
        #expect(document.lines.first { !$0.isInstrumental }?.text == "Headlights paint the overpass")
    }

    @Test func demoClientServesTheSongThroughTheRealLookup() async throws {
        let document = try #require(try await DemoSong.client().lyrics(for: DemoSong.track))
        #expect(document == LRCParser.parse(DemoSong.lrc, provider: "LRCLIB"))
    }

    @Test func demoClientNeverInventsLyricsForAnotherTrack() async throws {
        let other = SpotifyTrack(id: "x", name: "Some Other Song", artists: ["Someone"], album: "",
                                 artworkURL: nil, durationMs: 200_000)
        #expect(try await DemoSong.client().lyrics(for: other) == nil)
    }

    @Test @MainActor func engineCanSwapToTheDemoClientAndBack() async throws {
        let engine = LyricsEngine(lyricsSource: LRCLibClient())
        engine.setLyricsSource(DemoSong.client())
        let document = try #require(try await DemoSong.client().lyrics(for: DemoSong.track))
        #expect(document.lines.contains { $0.text == "Amber on the dashboard" })
        engine.setLyricsSource(LRCLibClient())
    }

    @Test @MainActor func disabledLyricsAreNotLookedUpOrSnapshotted() async throws {
        let engine = LyricsEngine(lyricsSource: DemoSong.client())
        engine.lyricsEnabled = false
        engine.connect(DemoPlayback())
        try await Task.sleep(for: .milliseconds(50))
        #expect(engine.track?.id == DemoSong.track.id)
        #expect(engine.document == nil)
        #expect(engine.snapshot()?.document == nil)
        engine.lyricsEnabled = true
        try await Task.sleep(for: .milliseconds(80))
        #expect(engine.document?.lines.contains { $0.text == "Amber on the dashboard" } == true)
    }
}

private struct DemoPlayback: NowPlayingSource {
    func currentlyPlaying() async throws -> NowPlaying? {
        let now = Date()
        let sample = PlaybackSample(trackID: DemoSong.track.id, progressMs: 30_000,
                                    durationMs: DemoSong.track.durationMs, isPlaying: true, sampledAt: now)
        return NowPlaying(track: DemoSong.track, sample: sample, rttMs: 0)
    }
}
