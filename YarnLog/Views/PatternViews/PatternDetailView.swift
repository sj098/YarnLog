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
    @State private var showEditPattern = false
    @State private var showDeleteAlert = false
    var pattern: Pattern
    
    private func deletePattern(_ pattern: Pattern) {
        modelContext.delete(pattern)
        try? modelContext.save()
        dismiss()
    }
    
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                InfoRowView(label: "Author", value: pattern.designer)
                InfoRowView(label: "Craft", value: pattern.craftDisplayName)
                InfoRowView(label: "Gauge", value: pattern.gauge ?? "N/A")
                InfoRowView(label: "Needles/Hooks", value: pattern.needles ?? "N/A")
                InfoRowView(label: "Yardage", value: pattern.yardage ?? "N/A")
                InfoRowView(label: "Notes", value: pattern.notesText)
            }
        }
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
        .sheet(isPresented: $showEditPattern) {
            EditPatternView(pattern: pattern)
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
