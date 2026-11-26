import Foundation

public enum DeviceKind: String, Codable, Sendable, CaseIterable {
    case laptop, desktop, phone, server

    public var label: String { rawValue.capitalized }
}

public struct Device: Identifiable, Codable, Sendable, Hashable {
    public let id: String
    public let tenantID: String
    public let name: String
    public let kind: DeviceKind
    public let owner: String
    public let lastSeen: Date
    public let isProtected: Bool

    public init(id: String, tenantID: String, name: String, kind: DeviceKind, owner: String, lastSeen: Date, isProtected: Bool) {
        self.id = id
        self.tenantID = tenantID
        self.name = name
        self.kind = kind
        self.owner = owner
        self.lastSeen = lastSeen
        self.isProtected = isProtected
    }
}

public enum DataSourceKind: String, Codable, Sendable, CaseIterable {
    case microsoft365, googleWorkspace, endpoint

    public var label: String {
        switch self {
        case .microsoft365: "Microsoft 365"
        case .googleWorkspace: "Google Workspace"
        case .endpoint: "Computers and laptops"
        }
    }
}

public enum ConnectionStatus: String, Codable, Sendable, CaseIterable {
    case notConnected, connecting, healthy, degraded, error

    public var label: String {
        switch self {
        case .notConnected: "Not connected"
        case .connecting: "Connecting"
        case .healthy: "Working normally"
        case .degraded: "Delayed"
        case .error: "Needs attention"
        }
    }
}

public struct DataSource: Identifiable, Codable, Sendable, Hashable {
    public let id: String
    public let tenantID: String
    public let kind: DataSourceKind
    public let status: ConnectionStatus
    public let lastSyncAt: Date?

    public init(id: String, tenantID: String, kind: DataSourceKind, status: ConnectionStatus, lastSyncAt: Date?) {
        self.id = id
        self.tenantID = tenantID
        self.kind = kind
        self.status = status
        self.lastSyncAt = lastSyncAt
    }
}
