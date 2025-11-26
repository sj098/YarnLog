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
    @State var selectedHex: Color = .gray
    @State private var selectedImage: UIImage? = nil
    @State private var showImagePicker = false
    var project: Project
    
    var body: some View {
        ScrollView {
            VStack {
                Text("Project: \(project.name)")
                    .font(.title2)
                    .bold()
                HStack(alignment: .top) {
                    VStack(alignment: .leading) {
                        InfoRowView(label: "Pattern", value: project.pattern ?? "")
                        InfoRowView(label: "Needles", value: String(project.needleSize))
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
        .navigationTitle("\(project.name)")
    }
}

#Preview {
    ProjectDetailView(project: Project.sample)
}
