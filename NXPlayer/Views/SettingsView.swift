import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: MediaStore

    var body: some View {
        NavigationView {
            ZStack {
                Theme.bg.ignoresSafeArea()
                Form {
                    Section(header: Text("当前片源").foregroundColor(Theme.sub)) {
                        HStack {
                            Image(systemName: "dot.radiowaves.left.and.right")
                                .foregroundColor(Theme.accent)
                            Text(store.currentSourceName).foregroundColor(Theme.text)
                            Spacer()
                            Text("\(store.items.count) 部").foregroundColor(Theme.sub)
                        }
                        Button {
                            Task { await store.refreshFromAPI() }
                        } label: {
                            HStack {
                                Image(systemName: "arrow.triangle.2.circlepath")
                                Text(store.isLoading ? "正在拉取..." : "重新拉取片源")
                            }
                        }
                        .disabled(store.isLoading)
                    }

                    Section(header: Text("内置片源（自动切换可用的）").foregroundColor(Theme.sub)) {
                        ForEach(MediaStore.builtinSources, id: \.name) { src in
                            HStack {
                                Text(src.name).foregroundColor(Theme.text)
                                Spacer()
                                if src.name == store.currentSourceName {
                                    Image(systemName: "checkmark.circle.fill").foregroundColor(Theme.accent)
                                }
                            }
                        }
                    }

                    Section(header: Text("自定义片源（苹果CMS V10）").foregroundColor(Theme.sub)) {
                        TextField("API 地址", text: $store.apiBase)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                        Text("填自己的接口后，会优先使用它。留空则自动轮播内置源。")
                            .font(.caption2).foregroundColor(Theme.sub)
                    }

                    Section(header: Text("弹幕").foregroundColor(Theme.sub)) {
                        Text("播放页点「弹幕开/关」切换。支持导入 bilibili 风格弹幕 xml：用文件App把 xml 放进「NX影视/Danmu/」目录即可自动加载。")
                            .font(.caption).foregroundColor(Theme.sub)
                    }

                    Section(header: Text("关于").foregroundColor(Theme.sub)) {
                        HStack {
                            Text("应用名称"); Spacer()
                            Text("NX影视").foregroundColor(Theme.sub)
                        }
                        HStack {
                            Text("版本"); Spacer()
                            Text("1.1.0 (2)").foregroundColor(Theme.sub)
                        }
                    }
                }
            }
            .navigationTitle("设置")
        }
    }
}
