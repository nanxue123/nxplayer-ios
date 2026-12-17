import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: MediaStore
    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationView {
            ZStack {
                Theme.bg.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        header
                        if store.isLoading {
                            ProgressView("加载中...").tint(Theme.accent)
                                .frame(maxWidth: .infinity).padding()
                        }
                        if let err = store.errorMessage {
                            Text(err).font(.footnote).foregroundColor(Theme.sub)
                                .padding(.horizontal)
                        }
                        Text("全部影片").font(.title3).fontWeight(.semibold)
                            .foregroundColor(Theme.text).padding(.horizontal)

                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(store.items) { item in
                                NavigationLink(destination: DetailView(item: item)) {
                                    MediaCard(item: item)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.top)
                }
            }
            .navigationTitle("NX影视")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        Task { await store.refreshFromAPI() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(Theme.text)
                    }
                }
            }
        }
        .task {
            if store.items.count <= 6 {
                await store.refreshFromAPI()
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("想看什么，就搜什么")
                .font(.largeTitle).fontWeight(.bold)
                .foregroundColor(Theme.text)
            HStack(spacing: 6) {
                Image(systemName: "dot.radiowaves.left.and.right")
                    .font(.caption).foregroundColor(Theme.accent)
                Text("片源：\(store.currentSourceName) · 共 \(store.items.count) 部")
                    .font(.subheadline).foregroundColor(Theme.sub)
            }
        }
        .padding(.horizontal)
    }
}

struct MediaCard: View {
    let item: MediaItem

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            AsyncImage(url: URL(string: item.cover)) { phase in
                switch phase {
                case .success(let img):
                    img.resizable().scaledToFill()
                default:
                    ZStack {
                        Theme.surface2
                        Image(systemName: "film").font(.largeTitle).foregroundColor(Theme.sub)
                    }
                }
            }
            .frame(height: 150)
            .clipped()

            VStack(alignment: .leading, spacing: 4) {
                Text(item.title).font(.subheadline).fontWeight(.semibold)
                    .foregroundColor(Theme.text).lineLimit(1)
                Text(item.subtitle).font(.caption).foregroundColor(Theme.sub).lineLimit(1)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Theme.surface)
        .cornerRadius(12)
    }
}
