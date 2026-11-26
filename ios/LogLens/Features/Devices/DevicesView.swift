import SwiftUI
import LogLensKit

struct DevicesView: View {
    @Environment(AppModel.self) private var app
    @State private var state: Loadable<[Device]> = .idle

    var body: some View {
        NavigationStack {
            LoadableView(state, retry: load) { devices in
                if devices.isEmpty {
                    ContentUnavailableView("No devices yet",
                                           systemImage: "laptopcomputer",
                                           description: Text("Devices appear here once a data source is connected."))
                } else {
                    List {
                        Section {
                            ForEach(devices) { DeviceRow(device: $0) }
                        } header: {
                            let unprotected = devices.filter { !$0.isProtected }.count
                            Text(unprotected == 0 ? "All devices protected" : "\(unprotected) need attention")
                        }
                    }
                }
            }
            .navigationTitle("Devices")
            .refreshable { await load() }
            .task(id: app.selectedTenantID) { await load() }
        }
    }

    private func load() async {
        let tenantID = app.selectedTenantID
        state = await loadable(from: state) { try await app.api.devices(tenantID: tenantID) }
    }
}

struct DeviceRow: View {
    let device: Device

    private var symbol: String {
        switch device.kind {
        case .laptop: "laptopcomputer"
        case .desktop: "desktopcomputer"
        case .phone: "iphone"
        case .server: "server.rack"
        }
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.m) {
            Image(systemName: symbol)
                .font(.title2)
                .foregroundStyle(.secondary)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text(device.name).font(.headline)
                Text("\(device.owner) · Last seen: \(UKFormat.relative(device.lastSeen))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: device.isProtected ? "checkmark.shield.fill" : "exclamationmark.shield.fill")
                .foregroundStyle(device.isProtected ? .green : .orange)
                .accessibilityLabel(device.isProtected ? "Protected" : "Not protected")
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    DevicesView()
        .environment(AppModel.preview)
}
