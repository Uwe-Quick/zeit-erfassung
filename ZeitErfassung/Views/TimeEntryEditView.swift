import SwiftUI
import SwiftData

struct TimeEntryEditView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let entry: TimeEntry?
    let projects: [Project]

    @State private var selectedProjectID: Project.ID?
    @State private var start = Date()
    @State private var hoursText = ""
    @State private var note = ""

    private var activeProjects: [Project] {
        projects.filter { !$0.isArchived || $0.persistentModelID == entry?.project?.persistentModelID }
    }

    private var selectedProject: Project? {
        projects.first { $0.persistentModelID == selectedProjectID }
    }

    private var parsedHours: Double? {
        guard let value = Formatters.parseDecimal(hoursText), value > 0 else { return nil }
        return value
    }

    var body: some View {
        Form {
            Section("Projekt") {
                Picker("Projekt", selection: $selectedProjectID) {
                    Text("Ohne Projekt").tag(nil as Project.ID?)
                    ForEach(activeProjects) { project in
                        Text(project.name).tag(project.persistentModelID as Project.ID?)
                    }
                }
            }
            Section("Zeit") {
                DatePicker("Beginn", selection: $start)
                TextField("Dauer in Stunden (z. B. 1,5)", text: $hoursText)
                    .keyboardType(.decimalPad)
            }
            Section("Notiz") {
                TextField("Woran hast du gearbeitet?", text: $note, axis: .vertical)
                    .lineLimit(3...6)
            }
            if entry != nil {
                Section {
                    Button(role: .destructive) {
                        deleteEntry()
                    } label: {
                        Text("Eintrag löschen")
                    }
                }
            }
        }
        .navigationTitle(entry == nil ? "Zeit erfassen" : "Eintrag bearbeiten")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Abbrechen") {
                    dismiss()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Speichern") {
                    save()
                }
                .disabled(parsedHours == nil)
            }
        }
        .onAppear {
            guard let entry else { return }
            selectedProjectID = entry.project?.persistentModelID
            start = entry.start
            hoursText = Formatters.decimal(entry.hours())
            note = entry.note
        }
    }

    private func save() {
        guard let hours = parsedHours else { return }
        let duration = TimeInterval(hours * 3600)
        if let entry {
            entry.start = start
            entry.end = start.addingTimeInterval(duration)
            entry.note = note
            entry.project = selectedProject
        } else {
            modelContext.insert(TimeEntry(
                start: start,
                end: start.addingTimeInterval(duration),
                note: note,
                project: selectedProject
            ))
        }
        try? modelContext.save()
        dismiss()
    }

    private func deleteEntry() {
        guard let entry else { return }
        modelContext.delete(entry)
        try? modelContext.save()
        dismiss()
    }
}
