import Foundation
import Observation
import os

/// Parsed GitHub release matching CI tag format `build-N` (where `CFBundleVersion = 1000 + N`).
public struct ReleaseInfo: Equatable, Sendable {
    public let tagNumber: Int
    public let name: String
    public let notes: String?
    public let pageURL: URL

    /// Offset between a GitHub `build-N` tag and `CFBundleVersion`.
    public static let bundleVersionOffset = 1000
    public var buildNumber: Int { tagNumber + Self.bundleVersionOffset }
}

/// Pure parser for the GitHub Releases `releases/latest` JSON response.
public enum ReleaseParser {
    private struct Payload: Decodable {
        let tag_name: String
        let name: String?
        let body: String?
        let html_url: String
    }

    /// Validates tag format (`build-N`) and enforces `https://github.com` release URLs.
    public static func parse(_ data: Data) -> ReleaseInfo? {
        guard let payload = try? JSONDecoder().decode(Payload.self, from: data),
              payload.tag_name.hasPrefix("build-"),
              let number = Int(payload.tag_name.dropFirst("build-".count)),
              number >= 0,
              let url = URL(string: payload.html_url),
              url.scheme == "https",
              url.host() == "github.com"
        else { return nil }
        let title = payload.name.flatMap { $0.isEmpty ? nil : $0 } ?? payload.tag_name
        return ReleaseInfo(tagNumber: number, name: title, notes: payload.body, pageURL: url)
    }

    public static func isNewer(_ release: ReleaseInfo, than runningBundleVersion: String?) -> Bool {
        guard let runningBundleVersion, let running = Int(runningBundleVersion) else { return false }
        return release.buildNumber > running
    }
}

/// Ephemeral, cookie-free GitHub Releases update checker for native macOS SwiftUI apps.
/// Checks at most once per 24 hours automatically, or on demand via `checkNow()`.
@Observable @MainActor
public final class GitHubUpdateChecker {
    public enum ManualResult: Equatable {
        case upToDate
        case available(Int)
        case failed
    }

    public static let minimumInterval: TimeInterval = 24 * 60 * 60
    private static let lastCheckedKey = "updateLastChecked"
    private static let dismissedBuildKey = "updateDismissedBuild"

    private let endpoint: URL
    private let userAgent: String
    private let defaults: UserDefaults
    private let runningVersion: String?
    private let log: Logger

    public private(set) var latest: ReleaseInfo?
    public private(set) var lastChecked: Date?
    public private(set) var isChecking = false
    public private(set) var manualResult: ManualResult?
    private var dismissedBuild: Int

    public var available: ReleaseInfo? {
        guard let latest, latest.buildNumber > dismissedBuild else { return nil }
        return latest
    }

    public init(
        owner: String,
        repo: String,
        appName: String,
        bundleID: String,
        defaults: UserDefaults = .standard,
        runningVersion: String? = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String
    ) {
        self.endpoint = URL(string: "https://api.github.com/repos/\(owner)/\(repo)/releases/latest")!
        self.userAgent = appName
        self.defaults = defaults
        self.runningVersion = runningVersion
        self.log = Logger(subsystem: bundleID, category: "updates")
        self.lastChecked = defaults.object(forKey: Self.lastCheckedKey) as? Date
        self.dismissedBuild = defaults.integer(forKey: Self.dismissedBuildKey)
    }

    public func checkIfDue(autoCheckEnabled: Bool) async {
        guard autoCheckEnabled else { return }
        if let lastChecked, Date.now.timeIntervalSince(lastChecked) < Self.minimumInterval,
           lastChecked <= Date.now { return }
        await check(manual: false)
    }

    public func checkNow() async {
        await check(manual: true)
    }

    public func dismissBanner() {
        guard let latest else { return }
        dismissedBuild = latest.buildNumber
        defaults.set(dismissedBuild, forKey: Self.dismissedBuildKey)
    }

    private func check(manual: Bool) async {
        guard !isChecking else { return }
        isChecking = true
        defer { isChecking = false }
        if manual { manualResult = nil }

        let release = await fetchLatest()
        guard !Task.isCancelled else { return }

        let now = Date.now
        lastChecked = now
        defaults.set(now, forKey: Self.lastCheckedKey)

        guard let release else {
            if manual { manualResult = .failed }
            return
        }
        if ReleaseParser.isNewer(release, than: runningVersion) {
            latest = release
            if manual { manualResult = .available(release.buildNumber) }
        } else {
            latest = nil
            if manual { manualResult = .upToDate }
        }
    }

    private func fetchLatest() async -> ReleaseInfo? {
        let config = URLSessionConfiguration.ephemeral
        config.httpCookieStorage = nil
        config.httpShouldSetCookies = false
        config.urlCache = nil
        config.requestCachePolicy = .reloadIgnoringLocalCacheData
        config.timeoutIntervalForRequest = 10
        config.timeoutIntervalForResource = 10
        config.waitsForConnectivity = false

        let session = URLSession(configuration: config)
        defer { session.finishTasksAndInvalidate() }

        var request = URLRequest(url: endpoint, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 10)
        request.httpMethod = "GET"
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue(userAgent, forHTTPHeaderField: "User-Agent")

        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
                log.info("Update check: unexpected HTTP response")
                return nil
            }
            return ReleaseParser.parse(data)
        } catch {
            log.info("Update check failed: \(error.localizedDescription, privacy: .public)")
            return nil
        }
    }
}
