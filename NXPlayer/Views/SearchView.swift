import SwiftUI

struct SearchView: View {
    @EnvironmentObject var store: MediaStore
    @State private var query = ""

    private var results: [MediaItem] {
        let q = query.trimmingCharacters(in: .whitespaces)
        if q.isEmpty { return store.items }
        return store.items.filter {
            $0.title.localizedCaseInsensitiveContains(q) ||
            $0.category.localizedCaseInsensitiveContains(q) ||
            $0.year.contains(q)
        }
    }

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationView {
            ZStack {
                Theme.bg.ignoresSafeArea()
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(results) { item in
                            NavigationLink(destination: DetailView(item: item)) {
                                MediaCard(item: item)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding()
                    if results.isEmpty {
                        Text("没有找到匹配结果").foregroundColor(Theme.sub)
                            .padding().frame(maxWidth: .infinity)
                    }
                }
            }
            .navigationTitle("搜索")
            .searchable(text: $query, prompt: "片名 / 分类 / 年份")
        }
    }
}
