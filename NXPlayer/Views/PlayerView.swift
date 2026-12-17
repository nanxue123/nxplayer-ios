import SwiftUI
import AVKit

struct PlayerView: View {
    let episode: Episode
    let title: String
    @Environment(\.dismiss) private var dismiss
    @State private var player: AVPlayer?

    var body: some View {
        ZStack {
            Color.black.edgesIgnoringSafeArea(.all)
            if let player = player {
                VideoPlayer(player: player)
                    .edgesIgnoringSafeArea(.all)
            } else {
                ProgressView().colorInvert()
            }

            VStack {
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.title2).foregroundColor(.white)
                            .padding(10).background(Color.black.opacity(0.4))
                            .clipShape(Circle())
                    }
                    Spacer()
                    Text(title).font(.subheadline).foregroundColor(.white)
                        .lineLimit(1).padding(.trailing, 40)
                }
                .padding()
                Spacer()
            }
        }
        .onAppear {
            if let url = URL(string: episode.url) {
                let p = AVPlayer(url: url)
                p.play()
                player = p
            }
        }
        .onDisappear {
            player?.pause()
            player = nil
        }
    }
}
