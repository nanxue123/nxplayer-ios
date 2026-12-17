import Foundation

struct MediaItem: Identifiable, Codable, Hashable {
    var id: String
    var title: String
    var subtitle: String
    var cover: String
    var category: String
    var year: String
    var detail: String
    var episodes: [Episode]
}

struct Episode: Identifiable, Codable, Hashable {
    var id: String
    var title: String
    var url: String
}

enum DemoSource {
    static let items: [MediaItem] = [
        MediaItem(
            id: "demo-1",
            title: "Big Buck Bunny",
            subtitle: "动画 · 2008",
            cover: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/BigBuckBunny.jpg",
            category: "电影",
            year: "2008",
            detail: "开源 3D 动画短片，适合测试播放器解码能力。",
            episodes: [
                Episode(id: "demo-1-e1", title: "正片", url: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4")
            ]
        ),
        MediaItem(
            id: "demo-2",
            title: "Elephants Dream",
            subtitle: "动画 · 2006",
            cover: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ElephantsDream.jpg",
            category: "电影",
            year: "2006",
            detail: "世界上第一部完全用开源软件制作的动画短片。",
            episodes: [
                Episode(id: "demo-2-e1", title: "正片", url: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4")
            ]
        ),
        MediaItem(
            id: "demo-3",
            title: "For Bigger Joyrides",
            subtitle: "测试 · 2017",
            cover: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ForBiggerJoyrides.png",
            category: "测试",
            year: "2017",
            detail: "用于测试网络流播放的短片。",
            episodes: [
                Episode(id: "demo-3-e1", title: "正片", url: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4")
            ]
        ),
        MediaItem(
            id: "demo-4",
            title: "Sintel",
            subtitle: "动画 · 2010",
            cover: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/Sintel.jpg",
            category: "电影",
            year: "2010",
            detail: "Blender 基金会出品的开源动画电影。",
            episodes: [
                Episode(id: "demo-4-e1", title: "正片", url: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/Sintel.mp4")
            ]
        ),
        MediaItem(
            id: "demo-5",
            title: "Tears of Steel",
            subtitle: "科幻 · 2012",
            cover: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/TearsOfSteel.jpg",
            category: "电影",
            year: "2012",
            detail: "科幻短片，含大量特效镜头。",
            episodes: [
                Episode(id: "demo-5-e1", title: "正片", url: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/TearsOfSteel.mp4")
            ]
        ),
        MediaItem(
            id: "demo-6",
            title: "Big Buck Bunny (HLS)",
            subtitle: "直播流 · 测试",
            cover: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/BigBuckBunny.jpg",
            category: "测试",
            year: "2008",
            detail: "HLS(m3u8) 流播放测试。",
            episodes: [
                Episode(id: "demo-6-e1", title: "HLS", url: "https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8")
            ]
        )
    ]
}
