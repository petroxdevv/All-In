import Foundation

final class BatteryHistoryStore {
    private let fileURL: URL
    private let maxEntries = 5000

    init() {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("AllIn", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        fileURL = dir.appendingPathComponent("history.json")
    }

    func load() -> [BatterySnapshot] {
        guard let data = try? Data(contentsOf: fileURL) else { return [] }
        return (try? JSONDecoder().decode([BatterySnapshot].self, from: data)) ?? []
    }

    func append(_ snapshot: BatterySnapshot) {
        var history = load()
        history.append(snapshot)
        if history.count > maxEntries {
            history.removeFirst(history.count - maxEntries)
        }
        if let data = try? JSONEncoder().encode(history) {
            try? data.write(to: fileURL, options: .atomic)
        }
    }
}
