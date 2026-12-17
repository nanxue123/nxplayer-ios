import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: MediaStore

    var body: some View {
        NavigationView {
            ZStack {
                Theme.bg.ignoresSafeArea()
                Form {
                    Section(header: Text("数据源").foregroundColor(Theme.sub)) {
                        TextField("苹果CMS V10 API 地址", text: $store.apiBase)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                        Text("例如：https://你的域名/api.php/vodslist\n留空则使用内置示例片源")
                            .font(.caption2).foregroundColor(Theme.sub)
                        Button {
                            Task { await store.refreshFromAPI() }
                        } label: {
                            HStack {
                                Image(systemName: "arrow.triangle.2.circlepath")
                                Text("从 API 拉取影片")
                            }
                        }
                        .disabled(store.isLoading)
                    }

                    Section(header: Text("关于").foregroundColor(Theme.sub)) {
                        HStack {
                            Text("应用名称"); Spacer()
                            Text("NX影视").foregroundColor(Theme.sub)
                        }
                        HStack {
                            Text("版本"); Spacer()
                            Text("1.0.0 (1)").foregroundColor(Theme.sub)
                        }
                        HStack {
                            Text("内置片源"); Spacer()
                            Text("\(DemoSource.items.count) 部").foregroundColor(Theme.sub)
                        }
                    }
                }
            }
            .navigationTitle("设置")
        }
    }
}
