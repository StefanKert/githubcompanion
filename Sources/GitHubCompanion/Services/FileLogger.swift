import Foundation

actor FileLogger {
    static let shared = FileLogger()

    private let logURL: URL

    private init() {
        let baseURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
        let logDirectory = baseURL?.appendingPathComponent("GitHubCompanion", isDirectory: true)
        let fileURL = logDirectory?.appendingPathComponent("app.log")
        logURL = fileURL ?? URL(fileURLWithPath: "/tmp/githubcompanion.log")
        Self.prepareLogFile(at: logURL, directoryURL: logDirectory)
    }

    func log(level: String, message: String) {
        let timestamp = Date().formatted(date: .abbreviated, time: .standard)
        let entry = "[\(timestamp)] [\(level)] \(message)\n"
        guard let data = entry.data(using: .utf8) else { return }
        if let handle = try? FileHandle(forWritingTo: logURL) {
            handle.seekToEndOfFile()
            handle.write(data)
            try? handle.close()
        }
    }

    private static func prepareLogFile(at url: URL, directoryURL: URL?) {
        if let directoryURL {
            try? FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        }
        if !FileManager.default.fileExists(atPath: url.path) {
            _ = FileManager.default.createFile(atPath: url.path, contents: nil)
        }
    }
}
