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
    @State private var selectedImage: UIImage? = nil
    @State private var showImagePicker = false
    var yarn: YarnStash
    
    
    var body: some View {
        ScrollView {
            VStack {
                Text("\(yarn.name)")
                    .font(.title2)
                    .bold()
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
                    .cornerRadius(12)                }
            }
            .padding(20)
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
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(selectedImage: $selectedImage, isPresented: $showImagePicker)
        }
        .navigationTitle("\(yarn.name)")
    }
}

#Preview {
    YarnDetailView(yarn: YarnStash.sample)
}
