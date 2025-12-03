//
//  ProjectDetailView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 11/17/25.
//

import SwiftUI
import SwiftData

struct ProjectDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State var selectedHex: Color = .gray
    @State private var selectedImage: UIImage? = nil
    @State private var showImagePicker = false
    @State private var showEditProject = false
    @State private var showDeleteAlert = false
    @State private var showYarnSelector = false
    var project: Project
    
    private func deleteProject(_ project: Project) {
        modelContext.delete(project)
        try? modelContext.save()
        dismiss()
    }
    
    private func removeYarn(_ yarn: YarnStash) {
        if let index = project.yarns.firstIndex(of: yarn) {
            project.yarns.remove(at: index)
            try? modelContext.save()
        }
    }
    
    private var yarnsList: some View {
        List {
            ForEach(project.yarns) { yarn in
                HStack {
                    Circle()
                        .fill(Color(hex: yarn.hexCode ?? ""))
                        .frame(width: 30, height: 30)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(yarn.brand)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(yarn.name)
                            .font(.headline)
                    }
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button(role: .destructive) {
                        removeYarn(yarn)
                    } label: {
                        Label("Remove", systemImage: "trash")
                    }
                }
            }
        }
        .listStyle(.plain)
        .frame(height: CGFloat(project.yarns.count * 60))
    }
    
    var body: some View {
        ScrollView {
            VStack {
                HStack {
                    Image(systemName: project.status.icon)
                        .foregroundStyle(project.status.color)
                    Text(project.status.rawValue)
                        .font(.subheadline)
                        .foregroundStyle(project.status.color)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(project.status.color.opacity(0.15))
                )
                HStack(alignment: .top) {
                    VStack(alignment: .leading) {
                        InfoRowView(label: "Pattern", value: project.pattern ?? "")
                        InfoRowView(label: "Needles", value: project.needleSize ?? "")
                        InfoRowView(label: "Project Gauge", value: project.projectGauge ?? "")
                        InfoRowView(label: "My Gauge", value: project.gauge ?? "")
                        InfoRowView(label: "Size", value: project.size ?? "")
                        InfoRowView(label: "Date Started", value: project.dateStarted?.formatted(.dateTime.month(.abbreviated).day().year()) ?? "")
                        InfoRowView(label: "Date Ended", value: project.dateEnded?.formatted(.dateTime.month(.abbreviated).day().year()) ?? "")
                        InfoRowView(label: "Status", value: project.status.rawValue)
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
                        }
                        else {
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
                    HStack{
                        Text("Yarns Used")
                            .font(.headline)
                        Spacer()
                        Button {
                            showYarnSelector = true
                        } label: {
                            Image(systemName: "plus.circle.fill")
                        }
                    }
                    if project.yarns.isEmpty {
                        Text("No yarns added yet")
                            .foregroundStyle(.secondary)
                            .padding(.vertical, 8)
                    } else {
                        yarnsList
                    }
                }
                .padding(.vertical, 8)
                
                Divider()
                    .padding(.vertical, 8)
                Text("Project Color Scheme")
                    .font(.headline)
                ColorPicker("Choose a Color", selection: $selectedHex)
                PaletteColorView(
                    hexCode: selectedHex.toHex(),
                    paletteMode: "complement"
                )
            }
            .padding(20)
        }
        .navigationTitle(project.name)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showEditProject = true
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
            if let photoData = project.photo {
                selectedImage = UIImage(data: photoData)
            }
        }
        .onChange(of: selectedImage) { oldValue, newValue in
            if let newValue = newValue {
                project.photo = newValue.jpegData(compressionQuality: 0.8)
                try? modelContext.save()
            }
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(selectedImage: $selectedImage, isPresented: $showImagePicker)
        }
        .sheet(isPresented: $showEditProject) {
            EditProjectView(project: project)
        }
        .sheet(isPresented: $showYarnSelector) {
            YarnSelectorView(project: project)
        }
        .alert(isPresented: $showDeleteAlert) {
            Alert(
                title: Text("Delete Project"),
                message: Text("Are you sure you want to delete \(project.name)? This cannot be undone"),
                primaryButton: .cancel(),
                secondaryButton: .destructive(
                    Text("Delete")) {
                        deleteProject(project)
                    }
            )
        }
    }
}

#Preview {
    ProjectDetailView(project: Project.sample)
}
