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
    @AppStorage("stashSortAscending") private var stashSortAscending = true
    @State private var showAddYarn = false
    @State private var showDeleteAlert = false
    @State private var yarnToDelete: YarnStash? = nil
    @State private var filterThickness: YarnThickness? = nil
    @State private var searchText = ""
    
    var filteredSortedYarns: [YarnStash] {
        var result = yarns
        
        if !searchText.isEmpty {
            result = result.filter { yarn in
                yarn.name.localizedCaseInsensitiveContains(searchText) ||
                yarn.brand.localizedCaseInsensitiveContains(searchText) ||
                yarn.yarnColor.localizedCaseInsensitiveContains(searchText) ||
                yarn.fiberContent.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        if let thickness = filterThickness {
            result = result.filter { $0.thickness == thickness.rawValue }
        }
        
        let sorted: [YarnStash]
        switch stashSortOrder {
        case "date":
            sorted = result.sorted { $0.dateAdded < $1.dateAdded }
        case "name":
            sorted = result.sorted {$0.displayName < $1.displayName}
        case "brand":
            sorted = result.sorted {$0.brand < $1.brand}
        case "weight":
            sorted = result.sorted { yarn1, yarn2 in
                weightOrder(yarn1.thickness) < weightOrder(yarn2.thickness)
            }
        case "quantity":
            sorted = result.sorted {$0.quantity < $1.quantity}
        default:
            sorted = result
        }
        return stashSortAscending ? sorted : sorted.reversed()
    }
    
    private func weightOrder(_ thickness: String) -> Int {
        guard let yarnThickness = YarnThickness(rawValue: thickness) else {
            return 999
        }
        
        switch yarnThickness {
        case .lace: return 0
        case .fingering : return 1
        case .sport : return 2
        case .dk : return 3
        case .worsted: return 4
        case .bulky : return 5
        case .superBulky: return 6
        case .jumbo: return 7
        }
    }
    
    private func deleteYarn(_ yarn: YarnStash) {
        modelContext.delete(yarn)
        try? modelContext.save()
    }
    
    var body: some View {
        VStack {
            Text("Yarn count: \(filteredSortedYarns.count)")
                .font(.headline)
            
//            Button("Add Sample Yarns") {
//                for yarn in YarnStash.samples {
//                    modelContext.insert(yarn)
//                }
//                do {
//                    try modelContext.save()
//                } catch {
//                }
//            }
//            .buttonStyle(.borderedProminent)
            if filteredSortedYarns.isEmpty {
                ContentUnavailableView(
                    "No Yarn Yet",
                    systemImage: "cube.box.fill",
                    description: Text("Add a yarn to your stash to get started")
                )
            } else {
                List(filteredSortedYarns) { yarn in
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
        .searchable(text: $searchText, prompt: "Search yarns...")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    showAddYarn = true
                }) {
                    Image(systemName: "plus")
                }
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Menu {
                    Button {
                        filterThickness = nil
                    } label: {
                        if filterThickness == nil {
                            Label("All Weights", systemImage: "checkmark")
                        } else {
                            Text("All Weights")
                        }
                    }
                    
                    Divider()
                    
                    ForEach(YarnThickness.allCases, id: \.self) { thickness in
                        Button {
                            filterThickness = thickness
                        } label: {
                            if filterThickness == thickness {
                                Label(thickness.rawValue, systemImage: "checkmark")
                            } else {
                                Text(thickness.rawValue)
                            }
                        }
                    }
                } label: {
                    Image(systemName: "line.3.horizontal.decrease")
                }
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Menu {
                    Button {
                        if stashSortOrder == "name" {
                            stashSortAscending.toggle()
                        } else {
                            stashSortOrder = "name"
                            stashSortAscending = true
                        }
                    } label: {
                        HStack {
                            Text("Name")
                            Spacer()
                            if stashSortOrder == "name" {
                                Image(systemName: stashSortAscending ? "chevron.up" : "chevron.down")
                            }
                        }
                    }
                    Button {
                        if stashSortOrder == "brand" {
                            stashSortAscending.toggle()
                        } else {
                            stashSortOrder = "brand"
                            stashSortAscending = true
                        }
                    } label: {
                        HStack {
                            Text("Brand")
                            Spacer()
                            if stashSortOrder == "brand" {
                                Image(systemName: stashSortAscending ? "chevron.up" : "chevron.down")
                            }
                        }
                    }
                    Button {
                        if stashSortOrder == "weight" {
                            stashSortAscending.toggle()
                        } else {
                            stashSortOrder = "weight"
                            stashSortAscending = true
                        }
                    } label: {
                        HStack {
                            Text("Weight")
                            Spacer()
                            if stashSortOrder == "weight" {
                                Image(systemName: stashSortAscending ? "chevron.up" : "chevron.down")
                            }
                        }
                    }
                    Button {
                        if stashSortOrder == "quantity" {
                            stashSortAscending.toggle()
                        } else {
                            stashSortOrder = "quantity"
                            stashSortAscending = true
                        }
                    } label: {
                        HStack {
                            Text("Quantity")
                            Spacer()
                            if stashSortOrder == "quantity" {
                                Image(systemName: stashSortAscending ? "chevron.up" : "chevron.down")
                            }
                        }
                    }
                    Button {
                        if stashSortOrder == "date" {
                            stashSortAscending.toggle()
                        } else {
                            stashSortOrder = "date"
                            stashSortAscending = true
                        }
                    } label: {
                        HStack {
                            Text("Date Added")
                            Spacer()
                            if stashSortOrder == "date" {
                                Image(systemName: stashSortAscending ? "chevron.up" : "chevron.down")
                            }
                        }
                    }
                } label: {
                    Image(systemName: "arrow.up.arrow.down")
                }
            }
        }
        .fullScreenCover(isPresented: $showAddYarn) {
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
