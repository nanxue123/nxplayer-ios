import Foundation
import Combine

final class MediaStore: ObservableObject {
    @Published var items: [MediaItem] = DemoSource.items
    @Published var favorites: [String] = [] {
        didSet { save(favorites, key: "favorites") }
    }
    @Published var history: [PlayRecord] = [] {
        didSet { save(history, key: "history") }
    }
    @Published var apiBase: String = "" {
        didSet { UserDefaults.standard.set(apiBase, forKey: "apiBase") }
    }
    @Published var isLoading = false
    @Published var errorMessage: String?

    init() {
        self.favorites = load(key: "favorites") ?? []
        self.history = load(key: "history") ?? []
        self.apiBase = UserDefaults.standard.string(forKey: "apiBase") ?? ""
    }

    func isFavorite(_ id: String) -> Bool { favorites.contains(id) }

    func toggleFavorite(_ id: String) {
        if favorites.contains(id) {
            favorites.removeAll { $0 == id }
        } else {
            favorites.append(id)
        }
    }

    func recordPlay(item: MediaItem, episode: Episode) {
        let r = PlayRecord(
            id: UUID().uuidString,
            mediaId: item.id,
            mediaTitle: item.title,
            cover: item.cover,
            episodeTitle: episode.title,
            episodeURL: episode.url,
            date: Date()
        )
        history.insert(r, at: 0)
        if history.count > 100 { history = Array(history.prefix(100)) }
    }

    func clearHistory() { history = [] }

    @MainActor
    func refreshFromAPI() async {
        guard !apiBase.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "请先填入 API 地址"
            return
        }
        let trimmed = apiBase.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: "\(trimmed)?ac=videolist") else {
            errorMessage = "API 地址无效"
            return
        }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let parsed = try parseMACCMS(data)
            if parsed.isEmpty {
                errorMessage = "返回数据为空，检查接口是否为苹果CMS V10 格式"
            } else {
                items = parsed
            }
        } catch {
            errorMessage = "拉取失败：\(error.localizedDescription)"
        }
    }

    private func parseMACCMS(_ data: Data) throws -> [MediaItem] {
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let list = json["list"] as? [[String: Any]] else { return [] }
        return list.compactMap { d in
            let id = "\(d["vod_id"] ?? UUID().uuidString)"
            let title = d["vod_name"] as? String ?? "未命名"
            let cover = d["vod_pic"] as? String ?? ""
            let category = d["vod_class"] as? String ?? "影视"
            let year = d["vod_year"] as? String ?? ""
            let detail = d["vod_content"] as? String ?? ""
            let playRaw = d["vod_play_url"] as? String ?? ""
            let eps = playRaw.split(separator: "#").enumerated().compactMap { i, seg -> Episode? in
                let parts = seg.split(separator: "$", maxSplits: 1).map(String.init)
                if parts.count == 2 {
                    return Episode(id: "\(id)-e\(i)", title: parts[0], url: parts[1])
                } else if let u = URL(string: String(seg)), u.scheme != nil {
                    return Episode(id: "\(id)-e\(i)", title: "第\(i + 1)集", url: String(seg))
                }
                return nil
            }
            guard !eps.isEmpty else { return nil }
            return MediaItem(id: id, title: title, subtitle: "\(category) · \(year)",
                             cover: cover, category: category, year: year, detail: detail, episodes: eps)
        }
    }

    private func save<T: Encodable>(_ value: T, key: String) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    private func load<T: Decodable>(key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }
}

struct PlayRecord: Identifiable, Codable, Hashable {
    var id: String
    var mediaId: String
    var mediaTitle: String
    var cover: String
    var episodeTitle: String
    var episodeURL: String
    var date: Date
}
