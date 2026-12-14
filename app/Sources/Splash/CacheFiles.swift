import Foundation

/// The persistent SSD cache's folder and what it holds.
enum CacheFiles {
    /// The folder the options keep across restarts; nil where they keep no persistent cache.
    static func persistentDirectory(_ settings: ServeSettings) -> URL? {
        guard settings["--persistent-cache"] == "true" else { return nil }
        let path = settings["--cache-dir"] ?? "~/Library/Caches/Splash/prefix-cache"
        let expanded = (path as NSString).expandingTildeInPath
        let url = URL(fileURLWithPath: expanded, isDirectory: true).standardizedFileURL
        guard url.path != "/", url.path != NSHomeDirectory() else { return nil }
        return url
    }

    /// The bytes the files under `url` take on disk; zero where it is missing.
    static func bytes(at url: URL) -> Int64 {
        guard let files = FileManager.default.enumerator(
            at: url,
            includingPropertiesForKeys: [.isRegularFileKey, .totalFileAllocatedSizeKey, .fileSizeKey]
        ) else { return 0 }
        var total: Int64 = 0
        for case let file as URL in files {
            guard let values = try? file.resourceValues(
                forKeys: [.isRegularFileKey, .totalFileAllocatedSizeKey, .fileSizeKey]
            ), values.isRegularFile == true else { continue }
            total += Int64(values.totalFileAllocatedSize ?? values.fileSize ?? 0)
        }
        return total
    }
}
