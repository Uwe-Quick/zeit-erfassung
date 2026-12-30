import Foundation
import SwiftData

@Model
final class Project {
    var name: String
    var client: String
    var hourlyRate: Double
    var colorHex: String
    var isArchived: Bool
    var createdAt: Date

    @Relationship(deleteRule: .nullify, inverse: \TimeEntry.project)
    var timeEntries: [TimeEntry]?

    init(name: String, client: String = "", hourlyRate: Double = 0, colorHex: String = "3B82F6") {
        self.name = name
        self.client = client
        self.hourlyRate = hourlyRate
        self.colorHex = colorHex
        self.isArchived = false
        self.createdAt = Date()
    }
}
