//
//  YarnDetailView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 11/17/25.
//

import SwiftUI
import SwiftData

struct YarnDetailView: View {
    @AppStorage("measurementUnit") private var measurementUnit = "yards"
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var selectedImage: UIImage? = nil
    @State private var showImagePicker = false
    @State private var showEditYarn = false
    @State private var showDeleteAlert = false
    @State private var showProjectSelector = false
    var yarn: YarnStash
    
    
    private func deleteYarn(_ yarn: YarnStash) {
        modelContext.delete(yarn)
        try? modelContext.save()
        dismiss()
    }
    
    private func unlinkProject(_ project: Project) {
        if let index = project.yarns.firstIndex(of: yarn) {
            project.yarns.remove(at: index)
            try? modelContext.save()
        }
    }
    
    private var infoSection: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading) {
                InfoRowView(label: "Brand", value: yarn.brand)
                InfoRowView(label: "Length", value: yarn.displayLength(unit: measurementUnit) + " / " + "\(String(yarn.weight)) grams")
                InfoRowView(label: "Weight", value: yarn.thickness)
                InfoRowView(label: "Total length in stash", value: yarn.displayTotalLength(unit: measurementUnit))
                InfoRowView(label: "Color", value: yarn.yarnColor)
                InfoRowView(label: "Fiber", value: yarn.fiberContent)
                InfoRowView(label: "Quantity in stash", value: String(yarn.quantity))
                InfoRowView(label: "Notes", value: yarn.notesText)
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
    
    private var projectsList: some View {
        List {
            ForEach(yarn.projects ?? []) { project in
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
                        Label("Remove", systemImage: "trash")
                    }
                }
            }
        }
        .listStyle(.plain)
        .frame(height: CGFloat((yarn.projects?.count ?? 0) * 60))
    }
    
    private var projectsSection: some View {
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
            
            if let projects = yarn.projects, !projects.isEmpty {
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
    }
    
    private var colorPaletteSection: some View {
        Group {
            if let hexCode = yarn.hexCode {
                PaletteColorView(
                    hexCode: hexCode,
                    paletteMode: "analogic"
                )
            } else {
                VStack {
                    Text("No color set for this yarn")
                        .foregroundColor(.secondary)
                        .font(.caption)
                    Text("Add a hex code to generate palettes")
                        .foregroundColor(.secondary)
                        .font(.caption2)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }
        }
    }
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack {
                    infoSection
                    Spacer()
                    Divider()
                        .padding(.vertical, 8)
                    projectsSection
                    Spacer()
                    Divider()
                        .padding(.vertical, 8)
                    colorPaletteSection
                }
                .padding(20)
                .frame(minHeight: geometry.size.height)
            }
            .navigationTitle(yarn.name)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showEditYarn = true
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
                if let photoData = yarn.photo {
                    selectedImage = UIImage(data: photoData)
                }
            }
            .onChange(of: selectedImage) { oldValue, newValue in
                if let newValue = newValue {
                    yarn.photo = newValue.jpegData(compressionQuality: 0.8)
                    try? modelContext.save()
                }
            }
            .fullScreenCover(isPresented: $showImagePicker) {
                ImagePicker(selectedImage: $selectedImage, isPresented: $showImagePicker)
                    .presentationDetents([.large])
            }
            .fullScreenCover(isPresented: $showEditYarn) {
                EditYarnView(yarn: yarn)
                    .presentationDetents([.large])
            }
            .fullScreenCover(isPresented: $showProjectSelector) {
                YarnProjectSelectorView(yarn: yarn)
                    .presentationDetents([.large])
            }
            .alert(isPresented: $showDeleteAlert) {
                Alert(
                    title: Text("Delete Yarn"),
                    message: Text("Are you sure you want to delete \(yarn.name)? This cannot be undone"),
                    primaryButton: .cancel(),
                    secondaryButton: .destructive(
                        Text("Delete")) {
                            deleteYarn(yarn)
                        }
                )
            }
        }
    }
}

#Preview {
    YarnDetailView(yarn: YarnStash.sample)
}
