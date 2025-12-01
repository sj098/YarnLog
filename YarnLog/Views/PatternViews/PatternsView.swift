//
//  PatternsView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 11/17/25.
//

import SwiftUI
import SwiftData

struct PatternsView: View {
    @Query var patterns: [Pattern]
    @Environment(\.modelContext) private var modelContext
    @State private var showAddPattern = false
    @State private var showDeleteAlert = false
    @State private var patternToDelete: Pattern? = nil
    
    private func deletePattern(_ pattern: Pattern) {
        modelContext.delete(pattern)
        try? modelContext.save()
    }
    
    var body: some View {
        VStack {
            Text("Pattern count: \(patterns.count)")
                .font(.headline)
            
            Button("Add Sample Patterns") {
                for pattern in Pattern.samples {
                    modelContext.insert(pattern)
                }
                try? modelContext.save()
            }
            .buttonStyle(.borderedProminent)
            
            if patterns.isEmpty {
                ContentUnavailableView(
                    "No Patterns Saved",
                    systemImage: "book.fill",
                    description: Text("Add a pattern to get started")
                )
            } else {
                List(patterns) { pattern in
                    NavigationLink(value: pattern) {
                        Text(pattern.name)
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            patternToDelete = pattern
                            showDeleteAlert = true
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
                .navigationDestination(for: Pattern.self) { pattern in
                    PatternDetailView(pattern: pattern)
                }
            }
        }
        .navigationTitle("My Patterns")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    print("Search Ravelry Patterns")
                }) {
                    Image(systemName: "magnifyingglass")
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    showAddPattern = true
                }) {
                    Image(systemName: "plus")
                }
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    print("Filter Patterns")
                }) {
                    Image(systemName: "line.3.horizontal.decrease")
                }
            }
        }
        .searchable(text: .constant(""), prompt: "Search saved patterns")

        .sheet(isPresented: $showAddPattern) {
            AddPatternView()
        }
        .alert(isPresented: $showDeleteAlert) {
            Alert(
                title: Text("Delete Pattern"),
                message: Text("Are you sure you want to delete \(patternToDelete?.name ?? "this pattern")? This cannot be undone"),
                primaryButton: .cancel(),
                secondaryButton: .destructive(
                    Text("Delete")) {
                        if let pattern = patternToDelete {
                                deletePattern(pattern)
                            }
                    }
                )
        }
    }
}

#Preview {
    PatternsView()
}
