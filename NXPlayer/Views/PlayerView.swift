import SwiftUI
import AVKit

struct DanmuItem: Identifiable {
    let id = UUID()
    let time: Double
    let text: String
    let color: Color
}

struct PlayerView: View {
    let episode: Episode
    let title: String
    @Environment(\.dismiss) private var dismiss
    @State private var player: AVPlayer?
    @State private var resolving = true
    @State private var resolveError: String?
    @State private var danmu: [DanmuItem] = []
    @State private var showDanmu = true
    @State private var danmuLoaded = false
    @State private var timeObserver: Any?

    var body: some View {
        ZStack {
            Color.black.edgesIgnoringSafeArea(.all)

            if let player = player {
                VideoPlayer(player: player).edgesIgnoringSafeArea(.all)

                // 弹幕层
                if showDanmu {
                    DanmuOverlay(items: danmu, player: player)
                        .allowsHitTesting(false)
                }
            } else if resolving {
                VStack(spacing: 12) {
                    ProgressView().colorInvert()
                    Text("正在解析播放地址...").foregroundColor(.white.opacity(0.8)).font(.caption)
                }
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle").font(.title).foregroundColor(.white)
                    Text(resolveError ?? "播放地址解析失败").foregroundColor(.white).font(.subheadline)
                    Button("重试") { Task { await prepare() } }
                        .foregroundColor(.white).padding(.horizontal, 20).padding(.vertical, 8)
                        .background(Color.white.opacity(0.2)).cornerRadius(8)
                }
            }

            VStack {
                HStack {
                    Button { dismiss() } label: {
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
                HStack {
                    Spacer()
                    Button {
                        showDanmu.toggle()
                    } label: {
                        Text(showDanmu ? "弹幕开" : "弹幕关")
                            .font(.caption).foregroundColor(.white)
                            .padding(8).background(Color.black.opacity(0.5)).cornerRadius(8)
                    }
                    .padding()
                }
            }
        }
        .onAppear { Task { await prepare() } }
        .onDisappear {
            player?.pause()
            if let t = timeObserver, let p = player { p.removeTimeObserver(t) }
            player = nil
        }
    }

    @MainActor
    private func prepare() async {
        resolving = true
        resolveError = nil
        let playable = await MediaStore.resolvePlayable(episode.url)
        guard let url = URL(string: playable) else {
            resolving = false
            resolveError = "地址无效"
            return
        }
        let p = AVPlayer(url: url)
        player = p
        resolving = false
        p.play()
        loadLocalDanmu()
    }

    /// 从 App 文档目录加载弹幕 xml（用户可通过文件App导入到 NX影视/Danmu/）
    private func loadLocalDanmu() {
        guard !danmuLoaded else { return }
        danmuLoaded = true
        let fm = FileManager.default
        guard let docs = fm.urls(for: .documentDirectory, in: .userDomainMask).first else { return }
        let dir = docs.appendingPathComponent("Danmu")
        guard let files = try? fm.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil) else { return }
        for f in files where f.pathExtension.lowercased() == "xml" {
            if let xml = try? String(contentsOf: f, encoding: .utf8) {
                danmu.append(contentsOf: parseBilibiliXml(xml))
            }
        }
    }

    /// 解析bilibili风格弹幕xml: <d p="时间,模式,字号,颜色,...">内容</d>
    private func parseBilibiliXml(_ xml: String) -> [DanmuItem] {
        var out: [DanmuItem] = []
        let pattern = #"<d p="([^"]+)">(.*?)</d>"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: .dotMatchesLineSeparators) else { return out }
        let ns = xml as NSString
        let matches = regex.matches(in: xml, options: [], range: NSRange(location: 0, length: ns.length))
        for m in matches {
            guard m.numberOfRanges >= 3 else { continue }
            let p = ns.substring(with: m.range(at: 1)).split(separator: ",")
            let text = ns.substring(with: m.range(at: 2))
            let t = Double(p.first ?? "0") ?? 0
            let rgb = Int(p.dropFirst(3).first?.trimmingCharacters(in: .whitespaces) ?? "16777215") ?? 16777215
            let color = Color(red: Double((rgb >> 16) & 0xFF)/255,
                              green: Double((rgb >> 8) & 0xFF)/255,
                              blue: Double(rgb & 0xFF)/255)
            out.append(DanmuItem(time: t, text: text, color: color))
        }
        return out
    }
}

/// 简易弹幕滚动层：按播放器当前时间在屏幕上方滚动显示
struct DanmuOverlay: View {
    let items: [DanmuItem]
    let player: AVPlayer
    @State private var current: [DanmuItem] = []
    @State private var tick: Timer?

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {
                ForEach(current) { d in
                    Text(d.text)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(d.color)
                        .shadow(radius: 1)
                        .offset(x: geo.size.width)
                        .onAppear {
                            withAnimation(.linear(duration: 8)) {
                                // 触发到左侧
                            }
                        }
                }
            }
            .onAppear {
                tick = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
                    let t = player.currentTime().seconds
                    let active = items.filter { $0.time >= t && $0.time < t + 1 }
                    if !active.isEmpty { current = Array(active.prefix(8)) }
                }
            }
            .onDisappear { tick?.invalidate() }
        }
        .opacity(items.isEmpty ? 0 : 1)
    }
}
