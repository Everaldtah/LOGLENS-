import SwiftUI
import LogLensKit

struct RootTabView: View {
    var body: some View {
        TabView {
            AlertsFeedView()
                .tabItem { Label("Alerts", systemImage: "bell.badge") }
            ReportView()
                .tabItem { Label("Report", systemImage: "chart.line.uptrend.xyaxis") }
            DevicesView()
                .tabItem { Label("Devices", systemImage: "laptopcomputer.and.iphone") }
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
    }
}

#Preview {
    RootTabView()
        .environment(AppModel.preview)
}
