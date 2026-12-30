import SwiftUI
import SwiftData

struct ProjectEditView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let project: Project?

    @State private var name = ""
    @State private var client = ""
    @State private var rateText = ""
    @State private var colorHex = "3B82F6"
    @State private var isArchived = false

    private let palette = [
        "3B82F6", "22C55E", "F59E0B", "EF4444",
        "8B5CF6", "EC4899", "14B8A6", "64748B"
    ]

    var body: some View {
        Form {
            Section("Allgemein") {
                TextField("Projektname", text: $name)
                TextField("Kunde (optional)", text: $client)
            }
            Section("Verrechnung") {
                TextField("Stundensatz in € (optional)", text: $rateText)
                    .keyboardType(.decimalPad)
            }
            Section("Farbe") {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 44))], spacing: 12) {
                    ForEach(palette, id: \.self) { hex in
                        Circle()
                            .fill(Color(hex: hex))
                            .frame(width: 32, height: 32)
                            .overlay {
                                if hex == colorHex {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.white)
                                        .bold()
                                }
                            }
                            .onTapGesture {
                                colorHex = hex
                            }
                    }
                }
                .padding(.vertical, 4)
            }
            if project != nil {
                Section {
                    Toggle("Archiviert", isOn: $isArchived)
                }
                Section {
                    Button(role: .destructive) {
                        deleteProject()
                    } label: {
                        Text("Projekt löschen")
                    }
                }
            }
        }
        .navigationTitle(project == nil ? "Neues Projekt" : "Projekt bearbeiten")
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
                .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .onAppear {
            guard let project else { return }
            name = project.name
            client = project.client
            rateText = project.hourlyRate > 0 ? Formatters.decimal(project.hourlyRate) : ""
            colorHex = project.colorHex
            isArchived = project.isArchived
        }
    }

    private func save() {
        let rate = Formatters.parseDecimal(rateText) ?? 0
        if let project {
            project.name = name.trimmingCharacters(in: .whitespaces)
            project.client = client.trimmingCharacters(in: .whitespaces)
            project.hourlyRate = rate
            project.colorHex = colorHex
            project.isArchived = isArchived
        } else {
            modelContext.insert(Project(
                name: name.trimmingCharacters(in: .whitespaces),
                client: client.trimmingCharacters(in: .whitespaces),
                hourlyRate: rate,
                colorHex: colorHex
            ))
        }
        try? modelContext.save()
        dismiss()
    }

    private func deleteProject() {
        guard let project else { return }
        modelContext.delete(project)
        try? modelContext.save()
        dismiss()
    }
}
