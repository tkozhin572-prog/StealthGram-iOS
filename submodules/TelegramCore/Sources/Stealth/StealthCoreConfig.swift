import Foundation

public final class StealthCoreConfig: @unchecked Sendable {
    public static let shared = StealthCoreConfig()

    private let lock = NSLock()
    private let defaults = UserDefaults.standard

    private enum Keys {
        static let ghostReadReceipts = "stealthgram_ghost_read"
        static let ghostTyping = "stealthgram_ghost_typing"
        static let ghostOnline = "stealthgram_ghost_online"
        static let screenshotGuard = "stealthgram_screenshot_guard"
        static let stripMediaMetadata = "stealthgram_strip_metadata"
        static let antiPhishingLinks = "stealthgram_link_guard"
        static let radarEnabled = "stealthgram_radar_enabled"
    }

    private init() {
        self.defaults.register(defaults: [
            Keys.ghostReadReceipts: false,
            Keys.ghostTyping: false,
            Keys.ghostOnline: false,
            Keys.screenshotGuard: true,
            Keys.stripMediaMetadata: true,
            Keys.antiPhishingLinks: true,
            Keys.radarEnabled: true
        ])
    }

    public var ghostReadReceipts: Bool {
        get { return self.bool(forKey: Keys.ghostReadReceipts) }
        set { self.setBool(newValue, forKey: Keys.ghostReadReceipts) }
    }

    public var ghostTyping: Bool {
        get { return self.bool(forKey: Keys.ghostTyping) }
        set { self.setBool(newValue, forKey: Keys.ghostTyping) }
    }

    public var ghostOnline: Bool {
        get { return self.bool(forKey: Keys.ghostOnline) }
        set { self.setBool(newValue, forKey: Keys.ghostOnline) }
    }

    public var screenshotGuard: Bool {
        get { return self.bool(forKey: Keys.screenshotGuard) }
        set { self.setBool(newValue, forKey: Keys.screenshotGuard) }
    }

    public var stripMediaMetadata: Bool {
        get { return self.bool(forKey: Keys.stripMediaMetadata) }
        set { self.setBool(newValue, forKey: Keys.stripMediaMetadata) }
    }

    public var antiPhishingLinks: Bool {
        get { return self.bool(forKey: Keys.antiPhishingLinks) }
        set { self.setBool(newValue, forKey: Keys.antiPhishingLinks) }
    }

    public var radarEnabled: Bool {
        get { return self.bool(forKey: Keys.radarEnabled) }
        set { self.setBool(newValue, forKey: Keys.radarEnabled) }
    }

    public var activeShieldCount: Int {
        var count = 0
        if self.ghostReadReceipts { count += 1 }
        if self.ghostTyping { count += 1 }
        if self.ghostOnline { count += 1 }
        if self.screenshotGuard { count += 1 }
        if self.stripMediaMetadata { count += 1 }
        if self.antiPhishingLinks { count += 1 }
        if self.radarEnabled { count += 1 }
        return count
    }

    public func enableMaximumPrivacyPreset() {
        self.lock.lock()
        self.defaults.set(true, forKey: Keys.ghostReadReceipts)
        self.defaults.set(true, forKey: Keys.ghostTyping)
        self.defaults.set(true, forKey: Keys.ghostOnline)
        self.defaults.set(true, forKey: Keys.screenshotGuard)
        self.defaults.set(true, forKey: Keys.stripMediaMetadata)
        self.defaults.set(true, forKey: Keys.antiPhishingLinks)
        self.defaults.set(true, forKey: Keys.radarEnabled)
        self.lock.unlock()
    }

    private func bool(forKey key: String) -> Bool {
        self.lock.lock()
        let value = self.defaults.bool(forKey: key)
        self.lock.unlock()
        return value
    }

    private func setBool(_ value: Bool, forKey key: String) {
        self.lock.lock()
        self.defaults.set(value, forKey: key)
        self.lock.unlock()
    }
}

public struct StealthRadarEvent: Codable, Equatable, Sendable {
    public enum Kind: String, Codable, Equatable, Sendable {
        case typing
        case readOutbox
        case online
        case nameChange
        case messageEdit

        public var label: String {
            switch self {
            case .typing:
                return "Typing in DM"
            case .readOutbox:
                return "Read your message"
            case .online:
                return "Came online"
            case .nameChange:
                return "Changed name/tag"
            case .messageEdit:
                return "Edited message"
            }
        }
    }

    public let id: String
    public let peerId: Int64
    public let peerTitle: String
    public let kind: Kind
    public let detail: String
    public let timestamp: Int64

    public init(id: String, peerId: Int64, peerTitle: String, kind: Kind, detail: String, timestamp: Int64) {
        self.id = id
        self.peerId = peerId
        self.peerTitle = peerTitle
        self.kind = kind
        self.detail = detail
        self.timestamp = timestamp
    }
}

public final class StealthRadarStore: @unchecked Sendable {
    public static let shared = StealthRadarStore()

    private let lock = NSLock()
    private let defaults = UserDefaults.standard
    private let storageKey = "stealthgram_radar_events_v1"
    private let maxEvents = 250
    private var cachedEvents: [StealthRadarEvent]

    private init() {
        if let data = self.defaults.data(forKey: self.storageKey),
           let decoded = try? JSONDecoder().decode([StealthRadarEvent].self, from: data) {
            self.cachedEvents = decoded
        } else {
            self.cachedEvents = []
        }
    }

    public func record(peerId: Int64, peerTitle: String, kind: StealthRadarEvent.Kind, detail: String = "") {
        guard StealthCoreConfig.shared.radarEnabled else {
            return
        }
        let cleanTitle = peerTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty else {
            return
        }
        let now = Int64(Date().timeIntervalSince1970)
        self.lock.lock()
        if let latest = self.cachedEvents.first,
           latest.peerId == peerId,
           latest.kind == kind,
           (now - latest.timestamp) < 10 {
            self.lock.unlock()
            return
        }
        let event = StealthRadarEvent(
            id: UUID().uuidString,
            peerId: peerId,
            peerTitle: cleanTitle,
            kind: kind,
            detail: detail,
            timestamp: now
        )
        self.cachedEvents.insert(event, at: 0)
        if self.cachedEvents.count > self.maxEvents {
            self.cachedEvents.removeLast(self.cachedEvents.count - self.maxEvents)
        }
        if let encoded = try? JSONEncoder().encode(self.cachedEvents) {
            self.defaults.set(encoded, forKey: self.storageKey)
        }
        self.lock.unlock()
    }

    public func events() -> [StealthRadarEvent] {
        self.lock.lock()
        let result = self.cachedEvents
        self.lock.unlock()
        return result
    }

    public func clear() {
        self.lock.lock()
        self.cachedEvents.removeAll()
        self.defaults.removeObject(forKey: self.storageKey)
        self.lock.unlock()
    }
}

public enum StealthLinkGuard {
    private static let trackingParams: Set<String> = [
        "utm_source", "utm_medium", "utm_campaign", "utm_term", "utm_content",
        "fbclid", "gclid", "yclid", "mc_cid", "mc_eid", "igshid", "si"
    ]

    public static func sanitize(_ urlString: String) -> (cleaned: String, isSuspicious: Bool, reason: String?) {
        guard var components = URLComponents(string: urlString) else {
            return (urlString, false, nil)
        }
        let host = (components.host ?? "").lowercased()
        var reason: String? = nil
        if host.contains("xn--") {
            reason = "Internationalized domain (IDN/Punycode)"
        } else if let first = host.split(separator: ".").first, Int(first) != nil {
            let parts = host.split(separator: ".")
            if parts.count == 4 && parts.allSatisfy({ Int($0) != nil }) {
                reason = "Direct raw IP URL"
            }
        } else if host.contains("telegram") && !host.hasSuffix("telegram.org") && !host.hasSuffix("t.me") {
            reason = "Lookalike domain mimicking Telegram"
        }

        if let items = components.queryItems, !items.isEmpty {
            let filtered = items.filter { !self.trackingParams.contains($0.name.lowercased()) }
            components.queryItems = filtered.isEmpty ? nil : filtered
        }
        let cleaned = components.url?.absoluteString ?? urlString
        return (cleaned, reason != nil, reason)
    }
}
