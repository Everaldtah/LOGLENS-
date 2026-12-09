import SwiftUI
import LogLensKit

@main
struct LogLensApp: App {
    @State private var model = AppModel(api: MockAPIClient(latency: .milliseconds(400)))

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(model)
                .tint(Theme.accent)
                .task { await model.loadTenants() }
        }
    }
}
