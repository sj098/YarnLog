//
//  StashView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 11/17/25.
//

import SwiftUI
import SwiftData

struct StashView: View {
    @Environment(\.modelContext) private var modelContext  // ← Add this too
    @Query var yarns: [YarnStash]
    
    var body: some View {
        VStack {
            Text("Yarn count: \(yarns.count)")
                .font(.headline)
            
            // Test button to add yarn
            Button("Add Sample Yarns") {
                for yarn in YarnStash.samples {
                    modelContext.insert(yarn)
                }
                try? modelContext.save()
            }
            .buttonStyle(.borderedProminent)
            
            if yarns.isEmpty {
                ContentUnavailableView(
                    "No Yarn Yet",
                    systemImage: "cube.box.fill",
                    description: Text("Add a yarn to your stash to get started")
                )
            } else {
                List(yarns) { yarn in
                    NavigationLink(value: yarn) {
                        Text(yarn.name)
                    }
                }
                .navigationDestination(for: YarnStash.self) { yarn in
                    YarnDetailView(yarn: yarn)
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    print("Add Yarn")
                }) {
                    Image(systemName: "plus")
                }
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    print("Filter Yarns")
                }) {
                    Image(systemName: "line.3.horizontal.decrease")
                }
            }
        }
        .navigationTitle("My Stash")
    }
}

#Preview {
    StashView()
}
