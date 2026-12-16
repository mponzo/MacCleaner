import CryptoKit
import XCTest
@testable import AppUpdateTrust

final class AppUpdateTrustTests: XCTestCase {
    func testAllowsOfficialGitHubReleaseZipURL() {
        let url = URL(string: "https://github.com/mponzo/MacCleaner/releases/download/v0.3.0/MacCleaner-0.3.0.zip")!
        XCTAssertTrue(AppUpdateTrust.isAllowedZipURL(url))
    }

    func testRejectsOtherGitHubRepos() {
        let url = URL(string: "https://github.com/evil/malware/releases/download/v1/x.zip")!
        XCTAssertFalse(AppUpdateTrust.isAllowedZipURL(url))
    }

    func testRejectsHTTPAndNonGitHubHosts() {
        XCTAssertFalse(AppUpdateTrust.isAllowedZipURL(URL(string: "http://github.com/mponzo/MacCleaner/releases/download/v1/x.zip")!))
        XCTAssertFalse(AppUpdateTrust.isAllowedZipURL(URL(string: "https://evil.example/MacCleaner.zip")!))
        // CDN hosts are allowed only as redirect targets, not as declared zip_url.
        XCTAssertFalse(AppUpdateTrust.isAllowedZipURL(URL(string: "https://objects.githubusercontent.com/github-production-release-asset/123/x")!))
    }

    func testRejectsNonDownloadReleasePaths() {
        let url = URL(string: "https://github.com/mponzo/MacCleaner/tree/main/releases")!
        XCTAssertFalse(AppUpdateTrust.isAllowedZipURL(url))
    }

    func testAllowedRedirectHosts() {
        XCTAssertTrue(AppUpdateTrust.isAllowedDownloadHost("objects.githubusercontent.com"))
        XCTAssertTrue(AppUpdateTrust.isAllowedDownloadHost("release-assets.githubusercontent.com"))
        XCTAssertTrue(AppUpdateTrust.isAllowedDownloadHost("GitHub.com"))
        XCTAssertFalse(AppUpdateTrust.isAllowedDownloadHost("evil.example"))
        XCTAssertFalse(AppUpdateTrust.isAllowedDownloadHost(nil))
    }

    func testNormalizeSHA256Hex() {
        let ok = String(repeating: "ab", count: 32)
        XCTAssertEqual(AppUpdateTrust.normalizeSHA256Hex("  \(ok.uppercased())  "), ok)
        XCTAssertNil(AppUpdateTrust.normalizeSHA256Hex("deadbeef"))
        XCTAssertNil(AppUpdateTrust.normalizeSHA256Hex(String(repeating: "g", count: 64)))
    }

    func testTeamIdentifierParsing() {
        let sample = """
        Executable=/Applications/MacCleaner.app/Contents/MacOS/OpenCleanMyMac
        Identifier=com.maccleaner.app
        Format=app bundle with Mach-O universal (arm64 x86_64)
        TeamIdentifier=T6EB446J72
        """
        XCTAssertEqual(AppUpdateTrust.teamIdentifier(fromCodesignOutput: sample), "T6EB446J72")
        XCTAssertNil(AppUpdateTrust.teamIdentifier(fromCodesignOutput: "TeamIdentifier=not set\n"))
        XCTAssertNil(AppUpdateTrust.teamIdentifier(fromCodesignOutput: "Identifier=com.maccleaner.app\n"))
    }

    func testSHA256FileMatch() throws {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("AppUpdateTrustTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }

        let file = dir.appendingPathComponent("blob.bin")
        let payload = Data("mac-cleaner-update-trust".utf8)
        try payload.write(to: file)

        let digest = SHA256.hash(data: payload).map { String(format: "%02x", $0) }.joined()
        XCTAssertTrue(try AppUpdateTrust.sha256HexMatches(fileAt: file, expectedHex: digest))
        XCTAssertFalse(try AppUpdateTrust.sha256HexMatches(fileAt: file, expectedHex: String(repeating: "0", count: 64)))
    }
}
