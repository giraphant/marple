import Testing
import Foundation
@testable import MarpleKit

@Suite struct VaultIndexerDBPathTests {
    @Test func localStorageIsPerWorkspaceAndFollowsAliases() async throws {
        let fm = FileManager.default
        let base = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let root = base.appendingPathComponent("bts")
        let alias = base.appendingPathComponent("alias")
        try fm.createDirectory(at: root.appendingPathComponent("vault"), withIntermediateDirectories: true)
        defer { try? fm.removeItem(at: base) }
        try fm.createSymbolicLink(at: alias, withDestinationURL: root)
        let storage = WorkspaceStorage(workspaceRoot: root.path)
        let support = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        #expect(storage.directory.deletingLastPathComponent().path == support.path + "/Marple/Workspaces")
        #expect(WorkspaceStorage(workspaceRoot: alias.path).directory == storage.directory)
        #expect(WorkspaceStorage(workspaceRoot: base.path + "/other/bts").directory != storage.directory)
        defer { try? fm.removeItem(at: storage.directory) }
        _ = try VaultIndexer(workspaceRoot: root.path, indexDBPath: storage.indexPath).buildFull()
        _ = try await TermIndex(workspaceRoot: root.path, databasePath: storage.termsPath).refresh()
        #expect(fm.fileExists(atPath: storage.indexPath))
        #expect(fm.fileExists(atPath: storage.termsPath))
        #expect(!fm.fileExists(atPath: root.path + "/.marple"))
    }

    @Test func indexerWritesToOverridePathNotWorkspace() throws {
        let fm = FileManager.default
        let root = fm.temporaryDirectory.appendingPathComponent("marple-idx-\(UUID().uuidString)")
        let vault = root.appendingPathComponent("vault")
        try fm.createDirectory(at: vault, withIntermediateDirectories: true)
        try "---\ntype: note\ntitle: Hi\n---\nbody".write(
            to: vault.appendingPathComponent("a.md"), atomically: true, encoding: .utf8)

        let outDB = root.appendingPathComponent("container/index.sqlite")
        let indexer = VaultIndexer(workspaceRoot: root.path, indexDBPath: outDB.path)
        _ = try indexer.buildFull()

        #expect(fm.fileExists(atPath: outDB.path))
        #expect(!fm.fileExists(atPath: root.appendingPathComponent(".marple/index.sqlite").path))
        try? fm.removeItem(at: root)
    }
}
