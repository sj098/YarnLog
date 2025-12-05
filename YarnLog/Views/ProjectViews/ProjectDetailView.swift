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
    @State private var showPatternSelector = false
    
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
    
    private func unlinkPattern() {
        project.pattern = nil
        try? modelContext.save()
    }
    
    private var statusBadge: some View {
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
        .animation(.easeInOut, value: project.status)
    }
    
    private var infoSection: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading) {
                InfoRowView(label: "Pattern", value: project.patternName ?? "")
                InfoRowView(label: "Needles", value: project.needleSize ?? "")
                InfoRowView(label: "Project Gauge", value: project.projectGauge ?? "")
                InfoRowView(label: "My Gauge", value: project.gauge ?? "")
                InfoRowView(label: "Size", value: project.size ?? "")
                InfoRowView(label: "Date Started", value: project.dateStarted?.formatted(.dateTime.month(.abbreviated).day().year()) ?? "")
                InfoRowView(label: "Date Ended", value: project.dateEnded?.formatted(.dateTime.month(.abbreviated).day().year()) ?? "")
                InfoRowView(label: "Status", value: project.status.rawValue)
            }
            Spacer()
            photoSection
        }
    }
    
    private var photoSection: some View {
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
    
    private var colorSchemeSection: some View {
        VStack(alignment: .leading) {
            Text("Project Color Scheme")
                .font(.headline)
            ColorPicker("Choose a Color", selection: $selectedHex)
            PaletteColorView(
                hexCode: selectedHex.toHex(),
                paletteMode: "complement"
            )
        }
    }
    
    private var patternSection: some View {
        VStack {
            HStack {
                Text("Pattern Used")
                    .font(.headline)
                Spacer()
                Button {
                    showPatternSelector = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                }
            }
            
            if let pattern = project.pattern {
                List {
                    NavigationLink(value: pattern) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(pattern.name)
                                    .font(.headline)
                                Text("by \(pattern.designer)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                        }
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            unlinkPattern()
                        } label: {
                            Label("Unlink", systemImage: "link.badge.minus")
                        }
                    }
                }
                .listStyle(.plain)
                .frame(height: 60)
            } else {
                Text("No pattern linked yet")
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 8)
            }
        }
        .padding(.vertical, 8)
        .navigationDestination(for: Pattern.self) { pattern in
            PatternDetailView(pattern: pattern)
        }
    }
    private var yarnsSection: some View {
        VStack {
            HStack {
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
    }
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack {
                    statusBadge
                    infoSection
                    Spacer()
                    Divider()
                        .padding(.vertical, 8)
                    yarnsSection
                    Spacer()
                    Divider()
                        .padding(.vertical, 8)
                    patternSection
                    Spacer()
                    Divider()
                        .padding(.vertical, 8)
                    colorSchemeSection
                }
                .padding(20)
                .frame(minHeight: geometry.size.height)
                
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
            .fullScreenCover(isPresented: $showImagePicker) {
                ImagePicker(selectedImage: $selectedImage, isPresented: $showImagePicker)
                    .presentationDetents([.fraction(0.9)])
            }
            .fullScreenCover(isPresented: $showEditProject) {
                EditProjectView(project: project)
                    .presentationDetents([.fraction(0.9)])
            }
            .fullScreenCover(isPresented: $showYarnSelector) {
                YarnSelectorView(project: project)
                    .presentationDetents([.fraction(0.9)])
            }
            .fullScreenCover(isPresented: $showPatternSelector) {
                PatternSelectorView(project: project)
                    .presentationDetents([.fraction(0.9)])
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
}

#Preview {
    ProjectDetailView(project: Project.sample)
}
