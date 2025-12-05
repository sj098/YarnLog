//
//  ProjectsView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 11/17/25.
//

import SwiftUI
import SwiftData

struct ProjectsView: View {
    @Environment(\.modelContext) private var modelContext
    @AppStorage("projectSortOrder") private var projectSortOrder = "date"
    @Query(sort: \Project.dateStarted) var projects: [Project]
    @AppStorage("projectSortAscending") private var projectSortAscending = true
    @State private var showAddProject = false
    @State private var showDeleteAlert = false
    @State private var projectToDelete: Project? = nil
    @State private var filterStatus: ProjectStatus? = nil
    @State private var searchText = ""
    
    private func deleteProject(_ project: Project) {
        modelContext.delete(project)
        try? modelContext.save()
    }
    
    var filteredSortedProjects: [Project] {
        var result = projects
        if !searchText.isEmpty {
            result = result.filter { project in
                project.name.localizedCaseInsensitiveContains(searchText) ||
                (project.patternName?.localizedCaseInsensitiveContains(searchText) ?? false) ||
                project.status.rawValue.localizedCaseInsensitiveContains(searchText)
            }
        }
        if let status = filterStatus {
            result = result.filter { $0.status == status }
        }
        let sorted: [Project]
        switch projectSortOrder {
        case "name":
            sorted = result.sorted { $0.name < $1.name }
        case "date":
            sorted = result.sorted { project1, project2 in
                guard let date1 = project1.dateStarted else { return false }
                guard let date2 = project2.dateStarted else { return true }
                return date1 < date2
            }
        case "status":
            sorted = result.sorted { project1, project2 in
                statusOrder(project1.status) < statusOrder(project2.status)
            }
        default:
            sorted = result
        }
        return projectSortAscending ? sorted : sorted.reversed()
    }
    
    private func statusOrder(_ status: ProjectStatus) -> Int {
        switch status {
        case .planned: return 0
        case .inProgress: return 1
        case .onHold: return 2
        case .completed: return 3
        case .frogged: return 4
        }
    }
    
    var body: some View {
        VStack {
            Text("Project count: \(filteredSortedProjects.count)")
                .font(.headline)
            
//            Button("Add Sample Projects") {
//                for project in Project.samples {
//                    modelContext.insert(project)
//                }
//                try? modelContext.save()
//            }
//            .buttonStyle(.borderedProminent)
            
            if filteredSortedProjects.isEmpty {
                ContentUnavailableView(
                    "No Projects Yet",
                    systemImage: "long.text.page.and.pencil.fill",
                    description: Text("Add a project to get started")
                )
            } else {
                List(filteredSortedProjects) { project in
                    NavigationLink(value: project) {
                        HStack {
                            Text(project.name)
                            Spacer()
                            Text(project.status.rawValue)
                                .font(.caption)
                                .foregroundColor(project.status.color)
                        }                    }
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
        .searchable(text: $searchText, prompt: "Search projects...")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    showAddProject = true
                }) {
                    Image(systemName: "plus")
                }
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Menu {
                    Button {
                        filterStatus = nil
                    } label: {
                        if filterStatus == nil {
                            Label("All Statuses", systemImage: "checkmark")
                        } else {
                            Text("All Statuses")
                        }                    }
                    
                    Divider()
                    
                    ForEach(ProjectStatus.allCases, id: \.self) { status in
                        Button {
                            filterStatus = status
                        } label: {
                            HStack {
                                Image(systemName: status.icon)
                                    .foregroundColor(status.color)
                                Text(status.rawValue)
                                Spacer()
                                if filterStatus == status {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    Image(systemName: "line.3.horizontal.decrease")
                }
            }
            
            ToolbarItem(placement: .navigationBarLeading) {
                Menu {
                    Button {
                        if projectSortOrder == "name" {
                            projectSortAscending.toggle()
                        } else {
                            projectSortOrder = "name"
                            projectSortAscending = true
                        }
                    } label: {
                        HStack {
                            Text("Name")
                            Spacer()
                            if projectSortOrder == "name" {
                                Image(systemName: projectSortAscending ? "chevron.up" : "chevron.down")
                            }
                        }
                    }
                    
                    Button {
                        if projectSortOrder == "status" {
                            projectSortAscending.toggle()
                        } else {
                            projectSortOrder = "status"
                            projectSortAscending = true
                        }
                    } label: {
                        HStack {
                            Text("Status")
                            Spacer()
                            if projectSortOrder == "status" {
                                Image(systemName: projectSortAscending ? "chevron.up" : "chevron.down")
                            }
                        }
                    }
                    Button {
                        if projectSortOrder == "date" {
                            projectSortAscending.toggle()
                        } else {
                            projectSortOrder = "date"
                            projectSortAscending = true
                        }
                    } label: {
                        HStack {
                            Text("Date Started")
                            Spacer()
                            if projectSortOrder == "date" {
                                Image(systemName: projectSortAscending ? "chevron.up" : "chevron.down")
                            }
                        }
                    }
                } label: {
                    Image(systemName: "arrow.up.arrow.down")
                }
            }
        }
        .fullScreenCover(isPresented: $showAddProject) {
            AddProjectView()
                .presentationDetents([.fraction(0.9)])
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
