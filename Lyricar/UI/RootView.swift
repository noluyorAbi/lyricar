import SwiftUI

struct RootView: View {
    @State private var model = AppModel.shared
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            if Theme.style.usesCoverBackdrop && model.isGuestDemo {
                CoverBackdrop(url: model.engine.track?.artworkURL)
            } else {
                Theme.stage.ignoresSafeArea()
            }
            if model.isConnected {
                NowPlayingView(model: model)
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
            } else {
                ConnectView(model: model)
                    .transition(.opacity.combined(with: .offset(y: -12)))
            }
        }
        .id(model.theme)
        .animation(Theme.settle, value: model.isConnected)
        .preferredColorScheme(Theme.style.isLight ? .light : .dark)
        .sheet(isPresented: $model.showStylePicker) {
            StylePicker(model: model)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $model.showTrackSheet) {
            TrackInfoSheet(model: model)
        }
        .alert("Lyrics source", isPresented: $model.showLyricsNotice) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("These lyrics come from LRCLIB, not from Spotify. They belong to their rights holders. You can hide or report them from the menu.")
        }
        .onChange(of: scenePhase, initial: true) { _, phase in
            model.setPhoneActive(phase == .active)
        }
    }
}
