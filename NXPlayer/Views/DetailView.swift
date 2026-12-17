import SwiftUI

struct DetailView: View {
    @EnvironmentObject var store: MediaStore
    let item: MediaItem
    @State private var playingEpisode: Episode?

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    AsyncImage(url: URL(string: item.cover)) { phase in
                        if case .success(let img) = phase {
                            img.resizable().scaledToFill()
                        } else {
                            Theme.surface2
                        }
                    }
                    .frame(height: 220)
                    .clipped()

                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .top) {
                            Text(item.title).font(.title2).fontWeight(.bold)
                                .foregroundColor(Theme.text)
                            Spacer()
                            Button {
                                store.toggleFavorite(item.id)
                            } label: {
                                Image(systemName: store.isFavorite(item.id) ? "heart.fill" : "heart")
                                    .foregroundColor(store.isFavorite(item.id) ? Theme.accent : Theme.sub)
                                    .font(.title3)
                            }
                        }
                        Text(item.subtitle).font(.subheadline).foregroundColor(Theme.sub)
                        Text(item.detail).font(.body).foregroundColor(Theme.text.opacity(0.8))
                    }
                    .padding(.horizontal)

                    Text("选集 · \(item.episodes.count)").font(.headline)
                        .foregroundColor(Theme.text).padding(.horizontal)

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 64))], spacing: 10) {
                        ForEach(item.episodes) { ep in
                            Button {
                                playingEpisode = ep
                                store.recordPlay(item: item, episode: ep)
                            } label: {
                                Text(ep.title).font(.caption)
                                    .frame(maxWidth: .infinity, minHeight: 40)
                                    .background(Theme.surface2)
                                    .foregroundColor(Theme.text)
                                    .cornerRadius(8)
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 30)
            }
        }
        .navigationTitle(item.title)
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(item: $playingEpisode) { ep in
            PlayerView(episode: ep, title: "\(item.title) · \(ep.title)")
        }
    }
}
