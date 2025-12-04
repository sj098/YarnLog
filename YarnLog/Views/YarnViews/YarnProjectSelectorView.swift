//
//  YarnProjectSelectorView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 12/4/25.
//

import SwiftUI
import SwiftData

struct YarnProjectSelectorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var allProjects: [Project]
    @State private var selectedProjects: Set<Project> = []
    var yarn: YarnStash
    
    var availableProjects: [Project] {
        allProjects.filter { project in
            !(yarn.projects?.contains(project) ?? false)
        }
    }
    
    private func addSelectedProjects() {
        for project in selectedProjects {
            if !project.yarns.contains(yarn) {
                project.yarns.append(yarn)
            }
        }
        try? modelContext.save()
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if availableProjects.isEmpty {
                    ContentUnavailableView(
                        "All Projects Added",
                        systemImage: "checkmark.circle",
                        description: Text("This yarn is already used in all your projects")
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
    YarnProjectSelectorView(yarn: YarnStash.sample)
        .modelContainer(for: [Project.self, YarnStash.self], inMemory: true)
}
