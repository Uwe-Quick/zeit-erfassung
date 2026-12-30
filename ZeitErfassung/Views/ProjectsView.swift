import SwiftUI
import SwiftData

struct ProjectsView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Project.name)
    private var projects: [Project]

    @State private var isAddingProject = false

    var body: some View {
        List {
            if projects.isEmpty {
                ContentUnavailableView(
                    "Noch keine Projekte",
                    systemImage: "folder",
                    description: Text("Lege Projekte oder Kunden an, um deine Zeiten zuzuordnen.")
                )
            } else {
                ForEach(projects) { project in
                    NavigationLink {
                        ProjectEditView(project: project)
                    } label: {
                        projectRow(project)
                    }
                }
                .onDelete { indexSet in
                    indexSet.forEach { index in
                        modelContext.delete(projects[index])
                    }
                    try? modelContext.save()
                }
            }
        }
        .navigationTitle("Projekte")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isAddingProject = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Projekt anlegen")
            }
        }
        .sheet(isPresented: $isAddingProject) {
            NavigationStack {
                ProjectEditView(project: nil)
            }
        }
    }

    private func projectRow(_ project: Project) -> some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color(hex: project.colorHex))
                .frame(width: 14, height: 14)
            VStack(alignment: .leading, spacing: 2) {
                Text(project.name)
                if !project.client.isEmpty {
                    Text(project.client)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            if project.isArchived {
                Text("Archiviert")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if project.hourlyRate > 0 {
                Text(Formatters.currencyString(project.hourlyRate))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
