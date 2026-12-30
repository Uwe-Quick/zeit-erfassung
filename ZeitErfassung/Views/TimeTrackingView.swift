import SwiftUI
import SwiftData

struct TimeTrackingView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \TimeEntry.start, order: .reverse)
    private var entries: [TimeEntry]

    @Query(sort: \Project.name)
    private var projects: [Project]

    @State private var selectedProjectID: Project.ID?
    @State private var entryToEdit: TimeEntry?
    @State private var isAddingEntry = false

    private struct DayGroup: Identifiable {
        let day: Date
        let entries: [TimeEntry]
        var id: Date { day }
    }

    private var activeProjects: [Project] {
        projects.filter { !$0.isArchived }
    }

    private var selectedProject: Project? {
        projects.first { $0.persistentModelID == selectedProjectID }
    }

    private var runningEntry: TimeEntry? {
        entries.first { $0.isRunning }
    }

    private var groupedEntries: [DayGroup] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: entries) { calendar.startOfDay(for: $0.start) }
        return grouped
            .map { DayGroup(day: $0.key, entries: $0.value.sorted { $0.start > $1.start }) }
            .sorted { $0.day > $1.day }
    }

    var body: some View {
        List {
            timerSection
            entriesSection
        }
        .navigationTitle("Zeiterfassung")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isAddingEntry = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Zeit manuell erfassen")
            }
        }
        .sheet(isPresented: $isAddingEntry) {
            NavigationStack {
                TimeEntryEditView(entry: nil, projects: projects)
            }
        }
        .sheet(item: $entryToEdit) { entry in
            NavigationStack {
                TimeEntryEditView(entry: entry, projects: projects)
            }
        }
        .onAppear {
            if selectedProjectID == nil {
                selectedProjectID = activeProjects.first?.persistentModelID
            }
        }
    }

    private var timerSection: some View {
        Section("Timer") {
            if let running = runningEntry {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(Color(hex: running.project?.colorHex ?? "3B82F6"))
                            .frame(width: 12, height: 12)
                        Text(running.project?.name ?? "Ohne Projekt")
                            .font(.headline)
                    }
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        Text(Formatters.duration(running.durationMinutes(at: context.date)))
                            .font(.system(size: 40, weight: .bold, design: .monospaced))
                    }
                    Text("Start: \(Formatters.time(running.start)) Uhr")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 8)

                Button(role: .destructive) {
                    stopTimer(entry: running)
                } label: {
                    Label("Stopp", systemImage: "stop.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            } else {
                Picker("Projekt", selection: $selectedProjectID) {
                    ForEach(activeProjects) { project in
                        Text(project.name).tag(project.persistentModelID as Project.ID?)
                    }
                }
                .disabled(activeProjects.isEmpty)

                Button {
                    startTimer()
                } label: {
                    Label("Start", systemImage: "play.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(selectedProject == nil)

                if activeProjects.isEmpty {
                    Text("Lege zuerst ein Projekt im Tab „Projekte“ an.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var entriesSection: some View {
        Section("Erfasste Zeiten") {
            if groupedEntries.isEmpty {
                ContentUnavailableView(
                    "Noch keine Zeiten erfasst",
                    systemImage: "clock",
                    description: Text("Starte den Timer oder erfasse Zeiten manuell mit dem Plus-Button.")
                )
            } else {
                ForEach(groupedEntries) { group in
                    Section {
                        ForEach(group.entries) { entry in
                            Button {
                                entryToEdit = entry
                            } label: {
                                entryRow(entry)
                            }
                            .buttonStyle(.plain)
                            .swipeActions {
                                Button(role: .destructive) {
                                    delete(entry: entry)
                                } label: {
                                    Label("Löschen", systemImage: "trash")
                                }
                            }
                        }
                    } header: {
                        HStack {
                            Text(Formatters.dayHeader(group.day))
                            Spacer()
                            Text(Formatters.duration(group.entries.reduce(0) { $0 + $1.durationMinutes() }))
                        }
                    }
                }
            }
        }
    }

    private func entryRow(_ entry: TimeEntry) -> some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color(hex: entry.project?.colorHex ?? "999999"))
                .frame(width: 10, height: 10)
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.project?.name ?? "Ohne Projekt")
                if !entry.note.isEmpty {
                    Text(entry.note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(Formatters.duration(entry.durationMinutes()))
                    .monospacedDigit()
                if entry.isRunning {
                    Text("läuft")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text("\(Formatters.time(entry.start))–\(Formatters.time(entry.end ?? entry.start))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private func startTimer() {
        guard let project = selectedProject else { return }
        modelContext.insert(TimeEntry(start: Date(), project: project))
        try? modelContext.save()
    }

    private func stopTimer(entry: TimeEntry) {
        entry.end = Date()
        try? modelContext.save()
    }

    private func delete(entry: TimeEntry) {
        modelContext.delete(entry)
        try? modelContext.save()
    }
}
