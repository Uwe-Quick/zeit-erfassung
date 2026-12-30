import Foundation

enum CSVExporter {
    struct SummaryKey: Hashable {
        let projectName: String
        let client: String
        let hourlyRate: Double
    }

    static func makeCSV(entries: [TimeEntry]) -> String {
        var lines: [String] = []
        lines.append("Datum;Beginn;Ende;Projekt;Kunde;Stunden;Stundensatz EUR;Betrag EUR;Notiz")

        let sorted = entries.sorted { $0.start < $1.start }
        for entry in sorted {
            let hours = entry.hours()
            let rate = entry.project?.hourlyRate ?? 0
            let columns = [
                Formatters.shortDate(entry.start),
                Formatters.time(entry.start),
                entry.end.map { Formatters.time($0) } ?? "",
                escape(entry.project?.name ?? ""),
                escape(entry.project?.client ?? ""),
                Formatters.decimal(hours),
                Formatters.decimal(rate),
                Formatters.decimal(hours * rate),
                escape(entry.note)
            ]
            lines.append(columns.joined(separator: ";"))
        }

        lines.append("")
        lines.append("Zusammenfassung")
        lines.append("Projekt;Kunde;Stunden;Betrag EUR")

        var totals: [SummaryKey: (hours: Double, amount: Double)] = [:]
        for entry in sorted {
            let key = SummaryKey(
                projectName: entry.project?.name ?? "Ohne Projekt",
                client: entry.project?.client ?? "",
                hourlyRate: entry.project?.hourlyRate ?? 0
            )
            let hours = entry.hours()
            let current = totals[key] ?? (0, 0)
            totals[key] = (current.hours + hours, current.amount + hours * key.hourlyRate)
        }

        var totalHours = 0.0
        var totalAmount = 0.0
        for key in totals.keys.sorted(by: { $0.projectName < $1.projectName }) {
            guard let value = totals[key] else { continue }
            totalHours += value.hours
            totalAmount += value.amount
            lines.append([
                escape(key.projectName),
                escape(key.client),
                Formatters.decimal(value.hours),
                Formatters.decimal(value.amount)
            ].joined(separator: ";"))
        }

        lines.append("")
        lines.append(["Gesamt", "", Formatters.decimal(totalHours), Formatters.decimal(totalAmount)].joined(separator: ";"))
        return lines.joined(separator: "\n")
    }

    static func writeCSV(entries: [TimeEntry], month: Date) throws -> URL {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM"
        let filename = "Zeiten-\(formatter.string(from: month)).csv"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        let content = "\u{FEFF}" + makeCSV(entries: entries)
        try content.write(to: url, atomically: true, encoding: .utf8)
        return url
    }

    private static func escape(_ value: String) -> String {
        guard value.contains(";") || value.contains("\"") || value.contains("\n") else {
            return value
        }
        return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }
}
