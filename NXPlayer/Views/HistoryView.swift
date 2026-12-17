import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var store: MediaStore

    var body: some View {
        NavigationView {
            ZStack {
                Theme.bg.ignoresSafeArea()
                if store.history.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 44)).foregroundColor(Theme.sub)
                        Text("还没有播放记录").foregroundColor(Theme.sub)
                    }
                } else {
                    List {
                        ForEach(store.history) { rec in
                            HStack(spacing: 12) {
                                AsyncImage(url: URL(string: rec.cover)) { phase in
                                    if case .success(let img) = phase {
                                        img.resizable().scaledToFill()
                                    } else {
                                        Theme.surface2
                                    }
                                }
                                .frame(width: 60, height: 80).cornerRadius(6).clipped()

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(rec.mediaTitle).font(.subheadline).fontWeight(.semibold)
                                        .foregroundColor(Theme.text).lineLimit(1)
                                    Text(rec.episodeTitle).font(.caption).foregroundColor(Theme.sub)
                                    Text(rec.date, style: .relative).font(.caption2).foregroundColor(Theme.sub)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        .onDelete { indexSet in
                            store.history.remove(atOffsets: indexSet)
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("播放历史")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("清空") { store.clearHistory() }
                        .foregroundColor(Theme.accent)
                }
            }
        }
    }
}
