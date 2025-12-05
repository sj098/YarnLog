//
//  PatternsView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 11/17/25.
//

import SwiftUI
import SwiftData

struct PatternsView: View {
    @Environment(\.modelContext) private var modelContext
    @AppStorage("patternSortOrder") private var patternSortOrder = "date"
    @Query(sort: \Pattern.name) var patterns : [Pattern]
    @AppStorage("patternSortAscending") private var patternSortAscending = true
    @State private var showAddPattern = false
    @State private var showDeleteAlert = false
    @State private var patternToDelete: Pattern? = nil
    @State private var filterCraft: CraftType? = nil
    @State private var filterUsedInProject: Bool? = nil
    @State private var filterPurchased: Bool? = nil
    @State private var searchText = ""
    
    private func deletePattern(_ pattern: Pattern) {
        modelContext.delete(pattern)
        try? modelContext.save()
    }
    
    var filteredSortedPatterns: [Pattern] {
        var result = patterns
        if !searchText.isEmpty {
            result = result.filter { pattern in
                pattern.name.localizedCaseInsensitiveContains(searchText) ||
                pattern.designer.localizedCaseInsensitiveContains(searchText) ||
                (pattern.gauge?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
        if let craft = filterCraft {
            result = result.filter { $0.craft == craft }
        }
        if let usedInProject = filterUsedInProject {
            result = result.filter { $0.usedForProject == usedInProject }
        }
        if let purchased = filterPurchased {
            result = result.filter { $0.purchased == purchased }
        }
        let sorted: [Pattern]
        switch patternSortOrder {
        case "name":
            sorted = result.sorted { $0.name < $1.name }
        case "designer":
            sorted = result.sorted { $0.designer < $1.designer }
        default:
            sorted = result
        }
        
        return patternSortAscending ? sorted : sorted.reversed()
    }
    
    private var isFilterActive: Bool {
        filterCraft != nil || filterUsedInProject != nil || filterPurchased != nil
    }
    
    var body: some View {
        VStack {
            Text("Pattern count: \(filteredSortedPatterns.count)")
                .font(.headline)
            
//            Button("Add Sample Patterns") {
//                for pattern in Pattern.samples {
//                    modelContext.insert(pattern)
//                }
//                try? modelContext.save()
//            }
//            .buttonStyle(.borderedProminent)
            
            if patterns.isEmpty {
                ContentUnavailableView(
                    "No Patterns Saved",
                    systemImage: "book.fill",
                    description: Text("Add a pattern to get started")
                )
            } else {
                List(filteredSortedPatterns) { pattern in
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
        .navigationTitle("Pattern Wishlist")
        .searchable(text: $searchText, prompt: "Search patterns...")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    showAddPattern = true
                }) {
                    Image(systemName: "plus")
                }
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Menu {
                    Menu {
                        Button {
                            filterCraft = nil
                        } label: {
                            if filterCraft == nil {
                                Label("All Crafts", systemImage: "checkmark")
                            } else {
                                Text("All Crafts")
                            }                        }
                        Divider()
                        ForEach(CraftType.allCases, id: \.self) { craft in
                            Button {
                                filterCraft = craft
                            } label: {
                                if filterCraft == craft {
                                    Label(craft.displayName, systemImage: "checkmark")
                                } else {
                                    Text(craft.displayName)
                                }                            }
                        }
                    } label: {
                        Label("Craft", systemImage: "scissors")
                    }
                    
                    Divider()
                    
                    Menu {
                        Button {
                            filterUsedInProject = nil
                        } label: {
                            if filterUsedInProject == nil {
                                Label("All", systemImage: "checkmark")
                            } else {
                                Text("All")
                            }                        }
                        Button {
                            filterUsedInProject = true
                        } label: {
                            if filterUsedInProject == true {
                                Label("Used in Project", systemImage: "checkmark")
                            } else {
                                Text("Used in Project")
                            }                        }
                        Button {
                            filterUsedInProject = false
                        } label: {
                            if filterUsedInProject == false {
                                Label("Not Used", systemImage: "checkmark")
                            } else {
                                Text("Not Used")
                            }                        }
                    } label: {
                        Label("Project Status", systemImage: "folder")
                    }
                    
                    Divider()
                    
                    Menu {
                        Button {
                            filterPurchased = nil
                        } label: {
                            if filterPurchased == nil {
                                Label("All", systemImage: "checkmark")
                            } else {
                                Text("All")
                            }                        }
                        Button {
                            filterPurchased = true
                        } label: {
                            if filterPurchased == true {
                                Label("Purchased", systemImage: "checkmark")
                            } else {
                                Text("Purchased")
                            }                        }
                        Button {
                            filterPurchased = false
                        } label: {
                            if filterPurchased == false {
                                Label("Wishlist", systemImage: "checkmark")
                            } else {
                                Text("Wishlist")
                            }                        }
                    } label: {
                        Label("Purchase Status", systemImage: "cart")
                    }
                    
                    Divider()
                    
                    Button(role: .destructive) {
                        filterCraft = nil
                        filterUsedInProject = nil
                        filterPurchased = nil
                    } label: {
                        Label("Clear All Filters", systemImage: "xmark.circle")
                    }
                    
                } label: {
                    Image(systemName: "line.3.horizontal.decrease")
                }
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Menu {
                    Button {
                        if patternSortOrder == "name" {
                            patternSortAscending.toggle()
                        } else {
                            patternSortOrder = "name"
                            patternSortAscending = true
                        }
                    } label: {
                        HStack {
                            Text("Name")
                            Spacer()
                            if patternSortOrder == "name" {
                                Image(systemName: patternSortAscending ? "chevron.up" : "chevron.down")
                            }
                        }
                    }
                    Button {
                        if patternSortOrder == "designer" {
                            patternSortAscending.toggle()
                        } else {
                            patternSortOrder = "designer"
                            patternSortAscending = true
                        }
                    } label: {
                        HStack {
                            Text("Designer")
                            Spacer()
                            if patternSortOrder == "designer" {
                                Image(systemName: patternSortAscending ? "chevron.up" : "chevron.down")
                            }
                        }
                    }
                } label: {
                    Image(systemName: "arrow.up.arrow.down")
                }
            }
        }
        .fullScreenCover(isPresented: $showAddPattern) {
            AddPatternView()
                .presentationDetents([.fraction(0.9)])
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
