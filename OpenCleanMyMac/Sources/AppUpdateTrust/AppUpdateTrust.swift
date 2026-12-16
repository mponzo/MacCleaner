import CryptoKit
import Foundation

/// Trust checks for in-app updates: URL allowlist, ZIP digest, Developer ID Team ID.
public enum AppUpdateTrust {
    public static let expectedBundleID = "com.maccleaner.app"
    /// Apple Developer Team ID used for Developer ID Application signing (see docs/NOTARIZATION.md).
    public static let expectedTeamID = "T6EB446J72"

    /// Hosts allowed after GitHub Releases CDN redirects.
    public static let allowedRedirectHosts: Set<String> = [
        "github.com",
        "objects.githubusercontent.com",
        "release-assets.githubusercontent.com",
    ]

    /// Declared `zip_url` must be an HTTPS GitHub Releases asset for this repo.
    public static func isAllowedZipURL(_ url: URL) -> Bool {
        guard url.scheme?.lowercased() == "https" else { return false }
        guard let host = url.host?.lowercased(), host == "github.com" else { return false }
        // /mponzo/MacCleaner/releases/download/<tag>/<file>
        let parts = url.path.split(separator: "/", omittingEmptySubsequences: true)
        guard parts.count >= 5 else { return false }
        return parts[0].lowercased() == "mponzo"
            && parts[1].lowercased() == "maccleaner"
            && parts[2] == "releases"
            && parts[3] == "download"
            && !parts[4].isEmpty
    }

    public static func isAllowedDownloadHost(_ host: String?) -> Bool {
        guard let host else { return false }
        return allowedRedirectHosts.contains(host.lowercased())
    }

    /// Hex digest compare after hashing file contents with SHA-256.
    public static func sha256HexMatches(fileAt fileURL: URL, expectedHex: String) throws -> Bool {
        let expected = expectedHex.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard expected.count == 64, expected.allSatisfy(\.isHexDigit) else { return false }
        let data = try Data(contentsOf: fileURL, options: [.mappedIfSafe])
        let digest = SHA256.hash(data: data)
        let actual = digest.map { String(format: "%02x", $0) }.joined()
        return actual == expected
    }

    public static func normalizeSHA256Hex(_ raw: String) -> String? {
        let hex = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard hex.count == 64, hex.allSatisfy(\.isHexDigit) else { return nil }
        return hex
    }

    /// Parse `codesign -dv --verbose=2` stderr/stdout for TeamIdentifier.
    public static func teamIdentifier(fromCodesignOutput output: String) -> String? {
        for line in output.split(whereSeparator: \.isNewline) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("TeamIdentifier=") {
                let value = String(trimmed.dropFirst("TeamIdentifier=".count))
                return value == "not set" ? nil : value
            }
        }
        return nil
    }
}
