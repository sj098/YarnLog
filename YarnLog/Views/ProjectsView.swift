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
    @Environment(\.modelContext) private var modelContext  // ← Add this
    
    var body: some View {
        VStack {
            Text("Project count: \(projects.count)")
                .font(.headline)
            
            // ← Add this button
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
                }
                .navigationDestination(for: Project.self) { project in
                    ProjectDetailView(project: project)
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    print("Add Yarn")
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
        .navigationTitle("My Projects")
    }
}


#Preview {
    ProjectsView()
}
