//
//  PatternSelectorView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 12/4/25.
//

import SwiftUI
import SwiftData

struct PatternSelectorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var patterns: [Pattern]
    var project: Project
    
    private func linkPattern(_ pattern: Pattern) {
        project.pattern = pattern
        try? modelContext.save()
        dismiss()
    }
    
    private func unlinkPattern() {
        project.pattern = nil
        try? modelContext.save()
        dismiss()
    }
    
    var body: some View {
        NavigationStack {
            List {
                Section("Available Patterns") {
                    if patterns.isEmpty {
                        Text("No patterns available")
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(patterns) { pattern in
                            if pattern.id != project.pattern?.id {
                                Button {
                                    linkPattern(pattern)
                                } label: {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(pattern.name)
                                                .font(.headline)
                                                .foregroundColor(.primary)
                                            Text("by \(pattern.designer)")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                        Spacer()
                                        Image(systemName: "plus.circle")
                                            .foregroundColor(.blue)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Select Pattern")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    PatternSelectorView(project: Project.sample)
        .modelContainer(for: [Project.self, Pattern.self], inMemory: true)
}
