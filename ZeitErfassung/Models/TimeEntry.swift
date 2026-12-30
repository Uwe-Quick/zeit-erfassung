import Foundation
import SwiftData

@Model
final class TimeEntry {
    var start: Date
    var end: Date?
    var note: String

    @Relationship(deleteRule: .nullify, inverse: \Project.timeEntries)
    var project: Project?

    init(start: Date, end: Date? = nil, note: String = "", project: Project? = nil) {
        self.start = start
        self.end = end
        self.note = note
        self.project = project
    }

    var isRunning: Bool {
        end == nil
    }

    func durationMinutes(at now: Date = Date()) -> Int {
        let finish = end ?? now
        return max(0, Int(finish.timeIntervalSince(start) / 60))
    }

    func hours(at now: Date = Date()) -> Double {
        Double(durationMinutes(at: now)) / 60
    }
}
