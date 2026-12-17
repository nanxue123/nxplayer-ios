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
    @Published var currentSourceName: String = "内置片源"

    // 内置苹果CMS V10 采集站（已实测可用）。用户可在设置里改成自己的。
    static let builtinSources: [(name: String, base: String)] = [
        ("光速资源", "https://api.guangsuapi.com/api.php/provide/vod/"),
        ("量子资源", "http://cj.lziapi.com/api.php/provide/vod/"),
        ("非凡资源", "http://cj.ffzyapi.com/api.php/provide/vod/"),
        ("暴风资源", "https://bfzyapi.com/api.php/provide/vod/"),
        ("快车资源", "https://caiji.kczyapi.com/api.php/provide/vod/"),
    ]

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

    /// 启动/下拉时调用：优先用用户自定义源，否则依次尝试内置源直到成功。
    @MainActor
    func refreshFromAPI() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        if !apiBase.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let base = apiBase.trimmingCharacters(in: .whitespacesAndNewlines)
            if await loadSource(base, name: "自定义源") { return }
        }
        for src in MediaStore.builtinSources {
            if await loadSource(src.base, name: src.name) { return }
        }
        errorMessage = "所有片源均不可用，当前显示内置测试片。可到设置里填自己的 API 地址。"
    }

    @MainActor
    private func loadSource(_ base: String, name: String) async -> Bool {
        let trimmed = base.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: "\(trimmed)?ac=videolist") else { return false }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let parsed = try parseMACCMS(data)
            if parsed.isEmpty { return false }
            items = parsed
            currentSourceName = name
            return true
        } catch {
            return false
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
            // 苹果CMS 多播放组用 $$$ 分隔，取第一组
            let firstGroup = playRaw.components(separatedBy: "$$$").first ?? playRaw
            let eps = firstGroup.split(separator: "#").enumerated().compactMap { i, seg -> Episode? in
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

    /// 把采集站给的播放页地址解析成可直接播放的 m3u8/mp4。
    /// 光速资源的播放页 https://v.gsuus.com/play/xxx → .../xxx/index.m3u8
    static func resolvePlayable(_ raw: String) async -> String {
        guard let url = URL(string: raw) else { return raw }
        let lower = raw.lowercased()
        if lower.contains(".m3u8") || lower.contains(".mp4") { return raw }
        do {
            var req = URLRequest(url: url)
            req.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 15_0 like Mac OS X)", forHTTPHeaderField: "User-Agent")
            let (data, _) = try await URLSession.shared.data(for: req)
            if let html = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .isoLatin1) {
                let pattern = #"https?://[^\s"'<>]+\.(?:m3u8|mp4)[^\s"'<>]*"#
                if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
                   let m = regex.firstMatch(in: html, options: [],
                                            range: NSRange(html.startIndex..., in: html)),
                   let r = Range(m.range, in: html) {
                    return String(html[r])
                }
            }
        } catch { }
        // 兜底：光速资源规律 —— 播放页后拼 /index.m3u8
        if raw.contains("/play/") {
            return raw.hasSuffix("/") ? raw + "index.m3u8" : raw + "/index.m3u8"
        }
        return raw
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
