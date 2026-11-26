import Foundation

/// Realistic fake data. Every name, address and IP here is invented.
/// IPs use documentation ranges (RFC 5737).
public enum MockData {
    public static let primaryTenantID = "t-hartley"

    static func at(_ iso: String) -> Date {
        let formatter = ISO8601DateFormatter()
        return formatter.date(from: iso)!
    }

    // MARK: Tenants

    public static let tenants: [Tenant] = [
        Tenant(id: "t-hartley", name: "Hartley & Finch Accountants",
               plan: Plan(tier: .standard, pricePerDevicePence: 450), deviceCount: 24, riskScore: 62),
        Tenant(id: "t-brightside", name: "Brightside Dental Group",
               plan: Plan(tier: .trial, pricePerDevicePence: 450, trialEndsAt: at("2026-12-04T23:59:00Z")),
               deviceCount: 18, riskScore: 31),
        Tenant(id: "t-northgate", name: "Northgate Logistics",
               plan: Plan(tier: .standard, pricePerDevicePence: 400), deviceCount: 41, riskScore: 78)
    ]

    // MARK: Alerts

    public static let alerts: [SecurityAlert] = [
        SecurityAlert(
            id: "a-1001", tenantID: "t-hartley", ruleID: "LL-002", severity: .high,
            detectedAt: at("2026-11-26T07:42:00Z"),
            title: "Someone may have Sarah's password",
            whatHappened: "Sarah Okafor was sent 7 sign-in approval requests between 07:31 and 07:40 today. She denied 6, then approved one at 07:41.",
            whyItMatters: "If an attacker has her password, approving that request let them into her email and files.",
            confidence: .high,
            confidenceReason: "this pattern is a well-known trick to wear people down into tapping Approve.",
            steps: [
                RemediationStep(id: "a-1001-1", order: 1, text: "Call Sarah and ask if she approved a sign-in at 07:41."),
                RemediationStep(id: "a-1001-2", order: 2, text: "Sign Sarah out of all devices in Microsoft 365.",
                                deepLink: URL(string: "https://admin.microsoft.com/#/users")),
                RemediationStep(id: "a-1001-3", order: 3, text: "Reset Sarah's password."),
                RemediationStep(id: "a-1001-4", order: 4, text: "Switch her phone approvals to number matching so she has to type a code.")
            ],
            technicalDetails: [
                TechnicalDetail(label: "User", value: "sarah.okafor@hartleyfinch.example"),
                TechnicalDetail(label: "MFA denials", value: "6 in 9 minutes"),
                TechnicalDetail(label: "Successful sign-in IP", value: "203.0.113.45 (Netherlands)"),
                TechnicalDetail(label: "Source", value: "Entra ID sign-in logs")
            ]),
        SecurityAlert(
            id: "a-1002", tenantID: "t-hartley", ruleID: "LL-003", severity: .high,
            detectedAt: at("2026-11-25T16:18:00Z"),
            title: "Emails about invoices are being hidden",
            whatHappened: "A new rule in James Patel's mailbox moves any email containing \"invoice\" or \"payment\" to the RSS Feeds folder. It was created at 16:12 yesterday.",
            whyItMatters: "Criminals use rules like this to hide replies while they trick customers into paying a fake bank account.",
            confidence: .high,
            confidenceReason: "James's account has never created a rule like this before and it targets payment emails.",
            steps: [
                RemediationStep(id: "a-1002-1", order: 1, text: "Delete the rule from James's mailbox."),
                RemediationStep(id: "a-1002-2", order: 2, text: "Reset James's password and sign him out everywhere."),
                RemediationStep(id: "a-1002-3", order: 3, text: "Check the RSS Feeds folder for hidden emails from customers."),
                RemediationStep(id: "a-1002-4", order: 4, text: "Warn customers who were sent invoices this week to confirm bank details by phone.")
            ],
            technicalDetails: [
                TechnicalDetail(label: "Mailbox", value: "james.patel@hartleyfinch.example"),
                TechnicalDetail(label: "Rule name", value: "."),
                TechnicalDetail(label: "Action", value: "MoveToFolder: RSS Feeds"),
                TechnicalDetail(label: "Source", value: "Office 365 Management Activity (New-InboxRule)")
            ]),
        SecurityAlert(
            id: "a-1003", tenantID: "t-hartley", ruleID: "LL-001", severity: .high,
            status: .snoozed, detectedAt: at("2026-11-24T10:05:00Z"),
            snoozedUntil: at("2026-11-27T09:00:00Z"),
            title: "Priya signed in from two continents",
            whatHappened: "Priya Shah signed in from London at 09:12 and from Lagos, Nigeria at 09:58 on 24 Nov.",
            whyItMatters: "Nobody can travel that far in 46 minutes, so one of these sign-ins may be someone else.",
            confidence: .medium,
            confidenceReason: "it could be a VPN, but Priya has not used one before.",
            steps: [
                RemediationStep(id: "a-1003-1", order: 1, text: "Ask Priya if she uses a VPN or was travelling.", isDone: true),
                RemediationStep(id: "a-1003-2", order: 2, text: "If not, reset her password and sign her out everywhere."),
                RemediationStep(id: "a-1003-3", order: 3, text: "Turn on a rule to block sign-ins from countries you don't work in.")
            ],
            technicalDetails: [
                TechnicalDetail(label: "User", value: "priya.shah@hartleyfinch.example"),
                TechnicalDetail(label: "Sign-in 1", value: "198.51.100.12 (London, GB)"),
                TechnicalDetail(label: "Sign-in 2", value: "192.0.2.77 (Lagos, NG)"),
                TechnicalDetail(label: "Distance / time", value: "4,990 km in 46 min")
            ]),
        SecurityAlert(
            id: "a-1004", tenantID: "t-hartley", ruleID: "LL-004", severity: .medium,
            detectedAt: at("2026-11-23T02:30:00Z"),
            title: "Someone is guessing staff passwords",
            whatHappened: "One internet address tried to sign in to 14 different staff accounts 212 times between 02:10 and 02:28 on 23 Nov. All attempts failed.",
            whyItMatters: "Attackers try common passwords across many accounts hoping one person used a weak one.",
            confidence: .high,
            confidenceReason: "the attempts all came from one address and every one failed.",
            steps: [
                RemediationStep(id: "a-1004-1", order: 1, text: "Check every targeted account has phone approval turned on."),
                RemediationStep(id: "a-1004-2", order: 2, text: "Block the address 203.0.113.200 in Microsoft 365."),
                RemediationStep(id: "a-1004-3", order: 3, text: "Ask staff with short passwords to change them.")
            ],
            technicalDetails: [
                TechnicalDetail(label: "Source IP", value: "203.0.113.200"),
                TechnicalDetail(label: "Accounts targeted", value: "14"),
                TechnicalDetail(label: "Attempts", value: "212 (0 successful)")
            ]),
        SecurityAlert(
            id: "a-1005", tenantID: "t-hartley", ruleID: "LL-008", severity: .medium,
            status: .resolved, detectedAt: at("2026-11-20T13:47:00Z"),
            title: "Sign-in from a known bad address",
            whatHappened: "Tom Reid's account was used from an internet address that security researchers have linked to scams.",
            whyItMatters: "It may mean someone else is using Tom's account.",
            confidence: .medium,
            confidenceReason: "the address is on a threat list, but such lists are sometimes out of date.",
            steps: [
                RemediationStep(id: "a-1005-1", order: 1, text: "Check with Tom whether this was him.", isDone: true),
                RemediationStep(id: "a-1005-2", order: 2, text: "Reset Tom's password.", isDone: true),
                RemediationStep(id: "a-1005-3", order: 3, text: "Sign Tom out everywhere.", isDone: true)
            ],
            technicalDetails: [
                TechnicalDetail(label: "Source IP", value: "192.0.2.150"),
                TechnicalDetail(label: "Threat feed", value: "Abuse list (mock)")
            ]),
        SecurityAlert(
            id: "a-2001", tenantID: "t-northgate", ruleID: "LL-006", severity: .critical,
            detectedAt: at("2026-11-26T08:55:00Z"),
            title: "Hundreds of shared files renamed",
            whatHappened: "1,284 files in the Operations SharePoint site were renamed to end in \".lockd\" between 08:41 and 08:52 today, all by Dan Hughes's account.",
            whyItMatters: "This looks like ransomware, which locks your files so you can't work until you pay.",
            confidence: .high,
            confidenceReason: "the volume and the new file ending match how ransomware behaves.",
            steps: [
                RemediationStep(id: "a-2001-1", order: 1, text: "Disconnect Dan's laptop from Wi-Fi and the network now."),
                RemediationStep(id: "a-2001-2", order: 2, text: "Block Dan's account in Microsoft 365."),
                RemediationStep(id: "a-2001-3", order: 3, text: "Restore the Operations site from before 08:41 using SharePoint's restore."),
                RemediationStep(id: "a-2001-4", order: 4, text: "Tap Get expert help so our response team can check nothing else is affected.")
            ],
            technicalDetails: [
                TechnicalDetail(label: "User", value: "dan.hughes@northgate.example"),
                TechnicalDetail(label: "Files affected", value: "1,284 renamed"),
                TechnicalDetail(label: "Site", value: "/sites/Operations")
            ]),
        SecurityAlert(
            id: "a-3001", tenantID: "t-brightside", ruleID: "LL-005", severity: .high,
            detectedAt: at("2026-11-25T11:20:00Z"),
            title: "Unknown app can read reception's email",
            whatHappened: "The reception account gave an app called \"PDF Viewer Pro Online\" permission to read all its email and files at 11:14 yesterday.",
            whyItMatters: "The app's maker is unverified, so it could copy patient emails without anyone noticing.",
            confidence: .medium,
            confidenceReason: "the app is unverified and asked for far more access than a PDF viewer needs.",
            steps: [
                RemediationStep(id: "a-3001-1", order: 1, text: "Remove the app's access in Microsoft 365."),
                RemediationStep(id: "a-3001-2", order: 2, text: "Only let admins approve new apps from now on."),
                RemediationStep(id: "a-3001-3", order: 3, text: "Ask reception what they were trying to open.")
            ],
            technicalDetails: [
                TechnicalDetail(label: "App", value: "PDF Viewer Pro Online (unverified publisher)"),
                TechnicalDetail(label: "Permissions", value: "Mail.Read, Files.Read.All, offline_access")
            ])
    ]

    // MARK: Reports

    public static let reports: [RiskReport] = [
        RiskReport(
            id: "r-hartley-2026-48", tenantID: "t-hartley", weekStarting: at("2026-11-23T00:00:00Z"), score: 62,
            trend: [
                RiskPoint(weekStarting: at("2026-10-26T00:00:00Z"), score: 38),
                RiskPoint(weekStarting: at("2026-11-02T00:00:00Z"), score: 41),
                RiskPoint(weekStarting: at("2026-11-09T00:00:00Z"), score: 35),
                RiskPoint(weekStarting: at("2026-11-16T00:00:00Z"), score: 44),
                RiskPoint(weekStarting: at("2026-11-23T00:00:00Z"), score: 62)
            ],
            topRisks: [
                "Sarah Okafor's account may be in someone else's hands",
                "A hidden inbox rule targets payment emails",
                "Someone is guessing staff passwords overnight"
            ],
            actionsCompleted: 5,
            cyberEssentialsHints: [
                "Turn on phone approvals for the 3 accounts that still use passwords only.",
                "Remove admin rights from staff who don't need them day to day.",
                "Update the 2 laptops that are more than 14 days behind on security updates."
            ]),
        RiskReport(
            id: "r-northgate-2026-48", tenantID: "t-northgate", weekStarting: at("2026-11-23T00:00:00Z"), score: 78,
            trend: [
                RiskPoint(weekStarting: at("2026-11-16T00:00:00Z"), score: 40),
                RiskPoint(weekStarting: at("2026-11-23T00:00:00Z"), score: 78)
            ],
            topRisks: ["Possible ransomware on the Operations site"],
            actionsCompleted: 0,
            cyberEssentialsHints: ["Keep tested backups of shared files offline."]),
        RiskReport(
            id: "r-brightside-2026-48", tenantID: "t-brightside", weekStarting: at("2026-11-23T00:00:00Z"), score: 31,
            trend: [RiskPoint(weekStarting: at("2026-11-23T00:00:00Z"), score: 31)],
            topRisks: ["An unverified app can read reception's email"],
            actionsCompleted: 1,
            cyberEssentialsHints: ["Only let admins approve new apps."])
    ]

    // MARK: Devices

    public static let devices: [Device] = [
        Device(id: "d-1", tenantID: "t-hartley", name: "HF-LAPTOP-01", kind: .laptop, owner: "Sarah Okafor", lastSeen: at("2026-11-26T08:01:00Z"), isProtected: true),
        Device(id: "d-2", tenantID: "t-hartley", name: "HF-LAPTOP-02", kind: .laptop, owner: "James Patel", lastSeen: at("2026-11-26T07:55:00Z"), isProtected: true),
        Device(id: "d-3", tenantID: "t-hartley", name: "HF-LAPTOP-03", kind: .laptop, owner: "Priya Shah", lastSeen: at("2026-11-12T17:20:00Z"), isProtected: false),
        Device(id: "d-4", tenantID: "t-hartley", name: "HF-RECEPTION", kind: .desktop, owner: "Front desk", lastSeen: at("2026-11-26T08:30:00Z"), isProtected: true),
        Device(id: "d-5", tenantID: "t-hartley", name: "Tom's iPhone", kind: .phone, owner: "Tom Reid", lastSeen: at("2026-11-26T06:45:00Z"), isProtected: true),
        Device(id: "d-6", tenantID: "t-hartley", name: "HF-FILESERVER", kind: .server, owner: "Office", lastSeen: at("2026-11-26T08:59:00Z"), isProtected: true),
        Device(id: "d-7", tenantID: "t-northgate", name: "NG-OPS-07", kind: .laptop, owner: "Dan Hughes", lastSeen: at("2026-11-26T08:52:00Z"), isProtected: false),
        Device(id: "d-8", tenantID: "t-brightside", name: "BS-RECEPTION", kind: .desktop, owner: "Reception", lastSeen: at("2026-11-26T08:10:00Z"), isProtected: true)
    ]

    // MARK: Data sources

    public static let dataSources: [DataSource] = [
        DataSource(id: "ds-1", tenantID: "t-hartley", kind: .microsoft365, status: .healthy, lastSyncAt: at("2026-11-26T08:55:00Z")),
        DataSource(id: "ds-2", tenantID: "t-hartley", kind: .endpoint, status: .degraded, lastSyncAt: at("2026-11-26T06:00:00Z")),
        DataSource(id: "ds-3", tenantID: "t-northgate", kind: .microsoft365, status: .healthy, lastSyncAt: at("2026-11-26T08:58:00Z")),
        DataSource(id: "ds-4", tenantID: "t-brightside", kind: .microsoft365, status: .connecting, lastSyncAt: nil)
    ]
}
