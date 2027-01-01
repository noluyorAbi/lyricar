import LyricsKit
import SwiftUI

/// Spotify metadata lives here, apart from the lyrics canvas, so a live session
/// does not mix Spotify content with third-party lyrics on the same surface.
struct TrackInfoSheet: View {
    let model: AppModel

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                if let track = model.engine.track {
                    HStack(spacing: 12) {
                        AsyncImage(url: track.artworkURL) { image in
                            image.resizable().scaledToFill()
                        } placeholder: {
                            Theme.raised
                        }
                        .frame(width: 72, height: 72)
                        .clipShape(.rect(cornerRadius: 8))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(track.name).font(Theme.label(20)).foregroundStyle(Theme.ink)
                            Text(track.artistLine).font(Theme.label(15)).foregroundStyle(Theme.dim)
                        }
                    }
                    Text("Playback information from Spotify.")
                        .font(Theme.label(13))
                        .foregroundStyle(Theme.dim)
                    Button("Open Spotify") { SpotifyLink.open(track) }
                        .font(Theme.label(17))
                } else {
                    Text("Nothing playing").foregroundStyle(Theme.dim)
                }
                Spacer()
            }
            .padding(24)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Theme.stage)
            .navigationTitle("Track")
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.medium])
    }
}

struct LyricsSourceBar: View {
    let model: AppModel

    var body: some View {
        HStack {
            if model.isGuestDemo {
                Text("Demo lyrics written for Lyricar.")
            } else if model.engine.document != nil {
                Link("Lyrics from LRCLIB", destination: URL(string: "https://lrclib.net")!)
            } else if !model.lyricsEnabled {
                Text("Lyrics are off.")
            }
            Spacer()
        }
        .font(Theme.label(11))
        .foregroundStyle(Theme.faint)
    }
}
