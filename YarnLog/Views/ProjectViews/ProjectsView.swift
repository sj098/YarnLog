//
//  ProjectsView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 11/17/25.
//

import SwiftUI
import SwiftData

struct ProjectsView: View {
    @Query var projects: [Project]
    @Environment(\.modelContext) private var modelContext
    @State private var showAddProject = false
    @State private var showDeleteAlert = false
    @State private var projectToDelete: Project? = nil
    
    private func deleteProject(_ project: Project) {
        modelContext.delete(project)
        try? modelContext.save()
    }
    
    var body: some View {
        VStack {
            Text("Project count: \(projects.count)")
                .font(.headline)
            
            Button("Add Sample Projects") {
                for project in Project.samples {
                    modelContext.insert(project)
                }
                try? modelContext.save()
            }
            .buttonStyle(.borderedProminent)
            
            if projects.isEmpty {
                ContentUnavailableView(
                    "No Projects Yet",
                    systemImage: "long.text.page.and.pencil.fill",
                    description: Text("Add a project to get started")
                )
            } else {
                List(projects) { project in
                    NavigationLink(value: project) {
                        Text(project.name)
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            projectToDelete = project
                            showDeleteAlert = true
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
                .navigationDestination(for: Project.self) { project in
                    ProjectDetailView(project: project)
                }
            }
        }
        .navigationTitle("My Projects")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    showAddProject = true
                }) {
                    Image(systemName: "plus")
                }
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    print("Filter Projects")
                }) {
                    Image(systemName: "line.3.horizontal.decrease")
                }
            }
        }
        .sheet(isPresented: $showAddProject) {
            AddProjectView()
        }
        .alert(isPresented: $showDeleteAlert) {
            Alert(
                title: Text("Delete Project"),
                message: Text("Are you sure you want to delete \(projectToDelete?.name ?? "this project")? This cannot be undone"),
                primaryButton: .cancel(),
                secondaryButton: .destructive(
                    Text("Delete")) {
                        if let project = projectToDelete {
                                deleteProject(project)
                            }
                    }
                )
        }
    }
}


#Preview {
    ProjectsView()
}
