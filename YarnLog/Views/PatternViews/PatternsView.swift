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
    @Environment(\.modelContext) private var modelContext  // ← Add this
    
    var body: some View {
        VStack {
            Text("Pattern count: \(patterns.count)")
                .font(.headline)
            
            // ← Add this button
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
                }
                .navigationDestination(for: Pattern.self) { pattern in
                    PatternDetailView(pattern: pattern)
                }
            }
        }
        .toolbar {
            // Just search button for now
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    print("Search Ravelry Patterns")
                }) {
                    Image(systemName: "magnifyingglass")
                }
            }
        }
        .searchable(text: .constant(""), prompt: "Search saved patterns")
        .navigationTitle("My Patterns")
    }
}

#Preview {
    PatternsView()
}
