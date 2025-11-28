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
    @State private var showDeleteAlert = false
    @State private var yarnToDelete: YarnStash? = nil
    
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
                            yarnToDelete = yarn
                            showDeleteAlert = true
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
        .navigationTitle("My Stash")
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
        .sheet(isPresented: $showAddYarn) {
            AddYarnView()
        }
        .alert(isPresented: $showDeleteAlert) {
            Alert(
                title: Text("Delete Yarn"),
                message: Text("Are you sure you want to delete \(yarnToDelete?.name ?? "this yarn")? This cannot be undone"),
                primaryButton: .cancel(),
                secondaryButton: .destructive(
                    Text("Delete")) {
                        if let yarn = yarnToDelete {
                                deleteYarn(yarn)
                            }
                    }
                )
        }
    }
}

#Preview {
    StashView()
}
