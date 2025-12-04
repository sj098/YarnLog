//
//  PatternDetailView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 11/17/25.
//

import SwiftUI
import SwiftData

struct PatternDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var selectedImage: UIImage? = nil
    @State private var showImagePicker = false
    @State private var showEditPattern = false
    @State private var showDeleteAlert = false
    @State private var showProjectSelector = false
    @State var selectedHex: Color = .gray
    var pattern: Pattern
    
    private func deletePattern(_ pattern: Pattern) {
        modelContext.delete(pattern)
        try? modelContext.save()
        dismiss()
    }
    
    private func unlinkProject(_ project: Project) {
        project.pattern = nil
        try? modelContext.save()
    }
    
    private var projectsList: some View {
        List {
            ForEach(pattern.projects ?? []) { project in
                NavigationLink(value: project) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(project.name)
                                .font(.headline)
                            Text(project.status.rawValue)
                                .font(.caption)
                                .foregroundStyle(project.status.color)
                        }
                        Spacer()
                    }
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button(role: .destructive) {
                        unlinkProject(project)
                    } label: {
                        Label("Unlink", systemImage: "link.badge.minus")
                    }
                }
            }
        }
        .listStyle(.plain)
        .frame(height: CGFloat((pattern.projects?.count ?? 0) * 60))
    }
    
    var body: some View {
        ScrollView {
            HStack(alignment: .top) {
                VStack(alignment: .leading) {
                    InfoRowView(label: "Author", value: pattern.designer)
                    InfoRowView(label: "Craft", value: pattern.craftDisplayName)
                    InfoRowView(label: "Gauge", value: pattern.gauge ?? "N/A")
                    InfoRowView(label: "Needles/Hooks", value: pattern.needles ?? "N/A")
                    InfoRowView(label: "Yardage", value: pattern.yardage ?? "N/A")
                    HStack {
                        Text("Used in Project: ")
                            .foregroundColor(.secondary)
                        Text(pattern.usedForProject ? "Yes" : "No")
                    }
                    
                    HStack {
                        Text("Purchased: ")
                            .foregroundColor(.secondary)
                        Text(pattern.purchased ? "Yes" : "No")
                    }
                    InfoRowView(label: "Notes", value: pattern.notesText)
                }
                Spacer()
                VStack {
                    if let selectedImage = selectedImage {
                        Image(uiImage: selectedImage)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 50, height: 50)
                            .cornerRadius(5)
                        Button {
                            showImagePicker = true
                        } label: {
                            Text("Change Photo")
                                .font(.caption)
                        }
                    } else {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 100, height: 100)
                            .overlay(
                                Text("No photo yet")
                                    .font(.caption)
                            )
                        Button {
                            showImagePicker = true
                        } label: {
                            Text("Add Photo")
                        }
                    }
                }
            }
            Divider()
                .padding(.vertical, 8)
            
            VStack {
                HStack {
                    Text("Used in Projects")
                        .font(.headline)
                    Spacer()
                    Button {
                        showProjectSelector = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
                
                if let projects = pattern.projects, !projects.isEmpty {
                    projectsList
                } else {
                    Text("Not used in any projects yet")
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 8)
                }
            }
            .padding(.vertical, 8)
            .navigationDestination(for: Project.self) { project in
                ProjectDetailView(project: project)
            }

            Divider()
                .padding(.vertical, 8)
            Text("Pattern Color Scheme")
                .font(.headline)
            ColorPicker("Choose a color", selection: $selectedHex)
            PaletteColorView(
                hexCode: selectedHex.toHex(),
                paletteMode: "complement"
            )
        }
        .padding(20)
        .navigationTitle("\(pattern.name)")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showEditPattern = true
                } label: {
                    Image(systemName: "pencil")
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showDeleteAlert = true
                } label: {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
            }
        }
        .onAppear {
            if let photoData = pattern.photo {
                selectedImage = UIImage(data: photoData)
            }
        }
        .onChange(of: selectedImage) { oldValue, newValue in
            if let newValue = newValue {
                pattern.photo = newValue.jpegData(compressionQuality: 0.8)
                try? modelContext.save()
            }
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(selectedImage: $selectedImage, isPresented: $showImagePicker)
        }
        .sheet(isPresented: $showEditPattern) {
            EditPatternView(pattern: pattern)
        }
        .sheet(isPresented: $showProjectSelector) {
            ProjectSelectorView(pattern: pattern)
        }
        .alert(isPresented: $showDeleteAlert) {
            Alert(
                title: Text("Delete Project"),
                message: Text("Are you sure you want to delete \(pattern.name)? This cannot be undone"),
                primaryButton: .cancel(),
                secondaryButton: .destructive(
                    Text("Delete")) {
                        deletePattern(pattern)
                    }
            )
        }
    }
}

#Preview {
    PatternDetailView(pattern: Pattern.sample)
}
