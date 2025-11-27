//
//  StashView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 11/17/25.
//

import SwiftUI
import SwiftData

struct StashView: View {
    @Environment(\.modelContext) private var modelContext
    
    @AppStorage("stashSortOrder") private var stashSortOrder = "date"
    @Query(sort: \YarnStash.dateAdded) var yarns: [YarnStash]
    @State private var showAddYarn = false
    
    var sortedYarns: [YarnStash] {
        switch stashSortOrder {
        case "date":
            return yarns.sorted {$0.dateAdded < $1.dateAdded}
        case "name":
            return yarns.sorted {$0.displayName < $1.displayName}
        case "brand":
            return yarns.sorted {$0.brand < $1.brand}
        case "weight":
            return yarns.sorted {$0.thickness < $1.thickness}
        case "quantity":
            return yarns.sorted {$0.quantity < $1.quantity}
        default:
            return yarns
        }
    }
    
    private func deleteYarn(_ yarn: YarnStash) {
        modelContext.delete(yarn)
        try? modelContext.save()
    }
    
    var body: some View {
        VStack {
            Text("Yarn count: \(yarns.count)")
                .font(.headline)
            
            // Test button to add yarn
            Button("Add Sample Yarns") {
                for yarn in YarnStash.samples {
                    modelContext.insert(yarn)
                }
                do {
                    try modelContext.save()
                } catch {
                }
            }
            .buttonStyle(.borderedProminent)
            
            if yarns.isEmpty {
                ContentUnavailableView(
                    "No Yarn Yet",
                    systemImage: "cube.box.fill",
                    description: Text("Add a yarn to your stash to get started")
                )
            } else {
                List(sortedYarns) { yarn in
                    NavigationLink(value: yarn) {
                        Text(yarn.displayName)
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            deleteYarn(yarn)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
                .navigationDestination(for: YarnStash.self) { yarn in
                    YarnDetailView(yarn: yarn)
                }
                
            }
        }
        .sheet(isPresented: $showAddYarn) {
            AddYarnView()
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    showAddYarn = true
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
