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
        let crochet = CraftType.fromRavelryID(1)
        print("✅ ID 1 → \(crochet)")
        
        // Test knitting (id = 2)
        let knitting = CraftType.fromRavelryID(2)
        print("✅ ID 2 → \(knitting)")
        
        // Test invalid (id = 999)
        let invalid = CraftType.fromRavelryID(999)
        print("✅ ID 999 → \(invalid) (defaulted)") 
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
        let photo = RavelryPatternDetailResponse.Pattern.Photos(
            id: 123,
            squareURL: "https://example.com/photo.jpg"
        )
        return RavelryPatternDetailResponse.Pattern(
            id: Int.random(in: 1...99999),
            name: "Test Pattern \(Int.random(in: 1...100))",
            craft: RavelryPatternDetailResponse.Pattern.Craft(
                id: 2,
                name: "Knitting"
            ),
            patternAuthor: RavelryPatternDetailResponse.Pattern.PatternAuthor(
                id: 1,
                name: "Test Designer"
            ),
            photos: [photo],
            gauge: 22.0,
            gaugePattern: "Stockinette on larger needles",
            rowGauge: 30.0,
            patternNeedleSizes: [
                RavelryPatternDetailResponse.Pattern.PatternNeedleSizes(metric: 4.5),
                RavelryPatternDetailResponse.Pattern.PatternNeedleSizes(metric: 5.0)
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
