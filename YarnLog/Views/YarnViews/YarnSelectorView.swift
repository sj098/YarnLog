//
//  YarnSelectorView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 12/2/25.
//

import SwiftUI
import SwiftData

struct YarnSelectorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var allYarns: [YarnStash]
    @State private var selectedYarns: Set<YarnStash> = []
    var project: Project
    var availableYarns: [YarnStash] {
        allYarns.filter { yarn in
            !project.yarns.contains(yarn)
        }
    }
    
    private func addSelectedYarns() {
            for yarn in selectedYarns {
                if !project.yarns.contains(yarn) {
                    project.yarns.append(yarn)
                }
            }
            try? modelContext.save()
        }
    
    var body: some View {
        NavigationStack {
            Group {
                if availableYarns.isEmpty {
                    ContentUnavailableView(
                        "All Yarns Added",
                        systemImage: "checkmark.circle",
                        description: Text("This project already uses all your yarns")
                    )
                } else {
                    List(availableYarns) { yarn in
                        HStack {
                            Circle()
                                .fill(Color(hex: yarn.hexCode ?? ""))
                                .frame(width: 40, height: 40)
                            VStack(alignment: .leading) {
                                Text(yarn.name)
                                    .font(.headline)
                                Text(yarn.brand)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            if selectedYarns.contains(yarn) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.blue)
                            }
                            
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if selectedYarns.contains(yarn) {
                                selectedYarns.remove(yarn)
                            } else {
                                selectedYarns.insert(yarn)
                            }
                        }
                        
                    }
                }
            }
            .navigationTitle("Select Yarns")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add (\(selectedYarns.count))") {
                        addSelectedYarns()
                        dismiss()
                    }
                    .disabled(selectedYarns.isEmpty)
                }
            }
        }
    }
}

#Preview {
    YarnSelectorView(project: Project.sample)
        .modelContainer(for: YarnStash.self, inMemory: true)}
