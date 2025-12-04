//
//  ProjectSelectorView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 12/4/25.
//

import SwiftUI
import SwiftData

struct ProjectSelectorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var allProjects: [Project]
    @State private var selectedProjects: Set<Project> = []
    var pattern: Pattern
    
    var availableProjects: [Project] {
        allProjects.filter { project in
            project.pattern?.id != pattern.id
        }
    }
    
    private func addSelectedProjects() {
        for project in selectedProjects {
            project.pattern = pattern
        }
        try? modelContext.save()
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if availableProjects.isEmpty {
                    ContentUnavailableView(
                        "All Projects Linked",
                        systemImage: "checkmark.circle",
                        description: Text("All your projects are already linked to this pattern")
                    )
                } else {
                    List(availableProjects) { project in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(project.name)
                                    .font(.headline)
                                Text(project.status.rawValue)
                                    .font(.subheadline)
                                    .foregroundColor(project.status.color)
                            }
                            Spacer()
                            if selectedProjects.contains(project) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.blue)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if selectedProjects.contains(project) {
                                selectedProjects.remove(project)
                            } else {
                                selectedProjects.insert(project)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Select Projects")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add (\(selectedProjects.count))") {
                        addSelectedProjects()
                        dismiss()
                    }
                    .disabled(selectedProjects.isEmpty)
                }
            }
        }
    }
}

#Preview {
    ProjectSelectorView(pattern: Pattern.sample)
        .modelContainer(for: [Project.self, Pattern.self], inMemory: true)
}
