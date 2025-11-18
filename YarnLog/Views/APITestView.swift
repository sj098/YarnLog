//
//  APITestView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 11/16/25.
//

import SwiftUI
import SwiftData

struct APITestView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var patterns: [Pattern]
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("API Testing")
                    .font(.largeTitle)
                
                Button("Test Pattern Conversion") {
                    testPatternConversion()
                }
                .buttonStyle(.borderedProminent)
                
                Button("Test Craft Enum Conversion") {
                    testCraftConversion()
                }
                .buttonStyle(.bordered)
                
                Divider()
                
                Text("Patterns in Database: \(patterns.count)")
                    .font(.headline)
                
                List(patterns) { pattern in
                    VStack(alignment: .leading) {
                        Text(pattern.name)
                            .font(.headline)
                        Text(pattern.designer)
                            .font(.caption)
                        Text("Craft: \(pattern.craftDisplayName)")
                            .font(.caption)
                    }
                }
            }
            .padding()
            .navigationTitle("Test View")
        }
    }
    
    func testCraftConversion() {
        print("\n=== Testing Craft Enum Conversion ===")
        
        // Test crochet (id = 1)
        if let crochet = CraftType(rawValue: 1) {
            print("✅ ID 1 → \(crochet)")  // Should be .crochet
        }
        
        // Test knitting (id = 2)
        if let knitting = CraftType(rawValue: 2) {
            print("✅ ID 2 → \(knitting)")  // Should be .knitting
        }
        
        // Test invalid (id = 999)
        let invalid = CraftType(rawValue: 999) ?? .knitting
        print("✅ ID 999 → \(invalid) (defaulted)")  // Should default to .knitting
    }
    
    func testPatternConversion() {
        print("\n=== Testing Pattern Conversion ===")
        
        let mockPattern = createMockRavelryPattern()
        let converted = mockPattern.toPatternModel()
        
        print("Pattern ID: \(converted.patternID)")
        print("Name: \(converted.name)")
        print("Designer: \(converted.designer)")
        print("Craft: \(converted.craft)")
        print("Link: \(converted.link)")
        print("Gauge: \(converted.gauge ?? "nil")")
        print("Needles: \(converted.needles ?? "nil")")
        print("Yardage: \(converted.yardage ?? "nil")")
        
        // Save to database
        modelContext.insert(converted)
        try? modelContext.save()
        print("✅ Saved to database")
    }
    
    func createMockRavelryPattern() -> RavelryPatternDetailResponse.Pattern {
        return RavelryPatternDetailResponse.Pattern(
            id: Int.random(in: 1...99999),  // Random ID to create unique patterns
            name: "Test Pattern \(Int.random(in: 1...100))",
            craft: RavelryPatternDetailResponse.Pattern.Craft(id: 2, name: "Knitting"),
            patternAuthor: RavelryPatternDetailResponse.Pattern.PatternAuthor(
                id: 1,
                name: "Test Designer"
            ),
            photos: nil,
            gauge: "20 sts",
            rowGauge: "28 rows",
            patternNeedleSizes: [
                RavelryPatternDetailResponse.Pattern.PatternNeedleSizes(metric: 4.5)
            ],
            yardage: 800,
            yardageMax: 1000
        )
    }
}

#Preview {
    APITestView()
        .modelContainer(for: Pattern.self, inMemory: true)
}
