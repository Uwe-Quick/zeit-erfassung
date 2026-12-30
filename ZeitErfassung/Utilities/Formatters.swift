import Foundation

enum Formatters {
    private static let german = Locale(identifier: "de_DE")

    static func currencyString(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = german
        formatter.currencyCode = "EUR"
        return formatter.string(from: NSNumber(value: value)) ?? ""
    }

    static func decimal(_ value: Double) -> String {
        String(format: "%.2f", locale: german, value)
    }

    static func duration(_ minutes: Int) -> String {
        let hours = minutes / 60
        let rest = minutes % 60
        return String(format: "%d:%02d h", hours, rest)
    }

    static func parseDecimal(_ text: String) -> Double? {
        let normalized = text
            .trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: ",", with: ".")
        guard !normalized.isEmpty else { return nil }
        return Double(normalized)
    }

    static func startOfMonth(_ date: Date) -> Date {
        Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: date)) ?? date
    }

    static func dayHeader(_ date: Date) -> String {
        formatted(date, format: "EEEE, dd.MM.yyyy")
    }

    static func monthLabel(_ date: Date) -> String {
        formatted(date, format: "MMMM yyyy")
    }

    static func shortDate(_ date: Date) -> String {
        formatted(date, format: "dd.MM.yyyy")
    }

    static func time(_ date: Date) -> String {
        formatted(date, format: "HH:mm")
    }

    private static func formatted(_ date: Date, format: String) -> String {
        let formatter = DateFormatter()
        formatter.locale = german
        formatter.dateFormat = format
        return formatter.string(from: date)
    }
}
