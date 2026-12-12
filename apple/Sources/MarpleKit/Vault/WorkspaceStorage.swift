import CryptoKit
import Foundation

public struct WorkspaceStorage {
    public let directory: URL
    public var indexPath: String { directory.appendingPathComponent("index.sqlite").path }
    public var termsPath: String { directory.appendingPathComponent("terms.sqlite").path }

    public init(workspaceRoot: String) {
        let root = URL(fileURLWithPath: workspaceRoot).standardizedFileURL.resolvingSymlinksInPath()
        let digest = SHA256.hash(data: Data(root.path.utf8)).prefix(12)
        let key = digest.map { String(format: "%02x", $0) }.joined()
        directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Marple/Workspaces", isDirectory: true)
            .appendingPathComponent("\(root.lastPathComponent.prefix(48))-\(key)", isDirectory: true)
    }
}
