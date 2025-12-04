//
//  RavelrySearchView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 12/3/25.
//

import SwiftUI

struct RavelrySearchView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedPattern: RavelrySearchResponse.PatternResult?
    @State private var searchQuery = ""
    @State private var searchResults: [RavelrySearchResponse.PatternResult] = []
    @State private var isSearching = false
    @State private var errorMessage: String?
    @State private var hasSearched = false
    
    private func performSearch() {
        guard !searchQuery.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "Please enter a search term"
            return
        }
        isSearching = true
        errorMessage = nil
        searchResults = []
        hasSearched = true
        
        Task {
            do {
                let response = try await RavelryAPIService.shared.searchPatterns(query: searchQuery)
                await MainActor.run {
                    self.searchResults = response.patterns
                    self.isSearching = false
                }
            } catch let error as RavelryAPIError {
                await MainActor.run {
                    self.errorMessage = error.description
                    self.isSearching = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Search failed: \(error.localizedDescription)"
                    self.isSearching = false
                }
            }
        }
    }
    
    private func selectPattern(_ pattern: RavelrySearchResponse.PatternResult) {
        isSearching = true
        errorMessage = nil
        
        Task {
            do {
                print("🔍 Fetching details for pattern ID: \(pattern.id)")  // ✅ Debug
                
                let detailResponse = try await RavelryAPIService.shared.getPatternDetail(patternID: pattern.id)
                
                print("✅ Got detail response for: \(detailResponse.pattern.name)")  // ✅ Debug
                
                await MainActor.run {
                    selectedPattern = detailResponse.pattern.toSearchResult()
                    isSearching = false
                    dismiss()
                }
            } catch let error as RavelryAPIError {
                print("❌ Ravelry API Error: \(error.description)")  // ✅ Debug
                await MainActor.run {
                    errorMessage = "Failed to load pattern details: \(error.description)"
                    isSearching = false
                }
            } catch {
                print("❌ Unknown Error: \(error)")  // ✅ Debug
                await MainActor.run {
                    errorMessage = "Failed to load pattern details: \(error.localizedDescription)"
                    isSearching = false
                }
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                if let error = errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .padding()
                }
                
                if isSearching {
                    VStack(spacing: 16) {
                        ProgressView()
                            .scaleEffect(1.5)
                            .progressViewStyle(CircularProgressViewStyle())
                        Text("Searching Ravelry...")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if !hasSearched {
                    ContentUnavailableView(
                        "Search Ravelry Patterns",
                        systemImage: "magnifyingglass",
                        description: Text("Enter a search term below to find patterns")
                    )
                } else if searchResults.isEmpty {
                    ContentUnavailableView(
                        "No Results",
                        systemImage: "questionmark.circle",
                        description: Text("Try a different search term")
                    )
                } else {
                    List(searchResults, id: \.id) { pattern in
                        Button {
                            selectPattern(pattern)
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(pattern.name)
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                    Text("by \(pattern.designer.name)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .navigationTitle("Search Ravelry")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchQuery, prompt: "Search patterns")
            .onSubmit(of: .search) {
                performSearch()
            }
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
    @Previewable @State var selectedPattern: RavelrySearchResponse.PatternResult? = nil
    
    RavelrySearchView(selectedPattern: $selectedPattern)
}
