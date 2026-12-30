import SwiftUI
import SwiftData

struct ReportsView: View {
    @Query(sort: \TimeEntry.start)
    private var allEntries: [TimeEntry]

    @State private var month = Formatters.startOfMonth(Date())
    @State private var shareURL: URL?
    @State private var isSharing = false
    @State private var exportFailed = false

    private struct SummaryRow: Identifiable {
        let key: CSVExporter.SummaryKey
        let hours: Double
        let amount: Double
        var id: CSVExporter.SummaryKey { key }
    }

    private var calendar: Calendar { .current }

    private var monthEnd: Date {
        calendar.date(byAdding: .month, value: 1, to: month) ?? month
    }

    private var entries: [TimeEntry] {
        allEntries.filter { entry in
            !entry.isRunning && entry.start >= month && entry.start < monthEnd
        }
    }

    private var summary: [SummaryRow] {
        var totals: [CSVExporter.SummaryKey: (hours: Double, amount: Double)] = [:]
        for entry in entries {
            let key = CSVExporter.SummaryKey(
                projectName: entry.project?.name ?? "Ohne Projekt",
                client: entry.project?.client ?? "",
                hourlyRate: entry.project?.hourlyRate ?? 0
            )
            let hours = entry.hours()
            let current = totals[key] ?? (0, 0)
            totals[key] = (current.hours + hours, current.amount + hours * key.hourlyRate)
        }
        return totals
            .map { SummaryRow(key: $0.key, hours: $0.value.hours, amount: $0.value.amount) }
            .sorted { $0.key.projectName < $1.key.projectName }
    }

    private var totalHours: Double {
        summary.reduce(0) { $0 + $1.hours }
    }

    private var totalAmount: Double {
        summary.reduce(0) { $0 + $1.amount }
    }

    var body: some View {
        List {
            monthSection
            summarySection
            exportSection
        }
        .navigationTitle("Monatsreport")
        .sheet(isPresented: $isSharing) {
            if let shareURL {
                ActivityView(activityItems: [shareURL])
            }
        }
        .alert("Export fehlgeschlagen", isPresented: $exportFailed) {
            Button("OK", role: .cancel) {}
        }
    }

    private var monthSection: some View {
        Section {
            HStack {
                Button {
                    changeMonth(by: -1)
                } label: {
                    Image(systemName: "chevron.left")
                }
                .buttonStyle(.borderless)
                .accessibilityLabel("Vorheriger Monat")
                Spacer()
                Text(Formatters.monthLabel(month))
                    .font(.headline)
                Spacer()
                Button {
                    changeMonth(by: 1)
                } label: {
                    Image(systemName: "chevron.right")
                }
                .buttonStyle(.borderless)
                .accessibilityLabel("Nächster Monat")
            }
        }
    }

    private var summarySection: some View {
        Section("Auswertung") {
            if summary.isEmpty {
                ContentUnavailableView(
                    "Keine Daten in diesem Monat",
                    systemImage: "chart.bar",
                    description: Text("Erfasste Zeiten erscheinen hier automatisch.")
                )
            } else {
                ForEach(summary) { item in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.key.projectName)
                            if !item.key.client.isEmpty {
                                Text(item.key.client)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("\(Formatters.decimal(item.hours)) h")
                                .monospacedDigit()
                            Text(Formatters.currencyString(item.amount))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                HStack {
                    Text("Gesamt")
                        .bold()
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(Formatters.decimal(totalHours)) h")
                            .bold()
                            .monospacedDigit()
                        Text(Formatters.currencyString(totalAmount))
                            .bold()
                    }
                }
            }
        }
    }

    private var exportSection: some View {
        Section {
            Button {
                exportCSV()
            } label: {
                Label("CSV exportieren", systemImage: "square.and.arrow.up")
            }
            .disabled(entries.isEmpty)
        } footer: {
            Text("Erstellt eine Excel-kompatible Tabelle mit allen Einträgen und der Zusammenfassung für \(Formatters.monthLabel(month)).")
        }
    }

    private func changeMonth(by value: Int) {
        month = calendar.date(byAdding: .month, value: value, to: month) ?? month
    }

    private func exportCSV() {
        do {
            shareURL = try CSVExporter.writeCSV(entries: entries, month: month)
            isSharing = true
        } catch {
            exportFailed = true
        }
    }
}
