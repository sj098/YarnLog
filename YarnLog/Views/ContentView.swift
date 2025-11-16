//
//  ContentView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 11/12/25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var yarns: [YarnStash]
    
    var body: some View {
        VStack {
            Text("Yarn Log App")
                .font(.largeTitle)
            Text("You have \(yarns.count) yarns")
                .font(.headline)
            
            Button("Add Test Yarn") {

                let newYarn = YarnStash(
                    name: "Cascade 220",
                    brand: "Cascade Yarns",
                    dateAdded: Date.now,
                    yarnColor: "Red",
                    fiberContent: "100% Wool",
                    weight: "Worsted",
                    quantity: 3.0,
                    status: .owned)
                
                modelContext.insert(newYarn)
                
                do {
                    try modelContext.save()
                } catch {
                }
            }
            .buttonStyle(.bordered)

            Button("Add Sample Yarn") {
                let sampleYarn = YarnStash.sample
                modelContext.insert(sampleYarn)
                
                do {
                    try modelContext.save()
                } catch {
                    print("Error: \(error)")

                }
            }
            .buttonStyle(.bordered)

            Button("Add Multiple Samples") {
                for yarn in YarnStash.samples {
                    modelContext.insert(yarn)
                }
                
                do {
                    try modelContext.save()
                } catch {
                    print("Error: \(error)")
                }
            }
            .buttonStyle(.bordered)
            List(yarns) { yarn in
                            VStack(alignment: .leading) {
                                Text(yarn.name)
                                    .font(.headline)
                                Text("\(yarn.brand) - \(yarn.yarnColor) (\(yarn.quantity))")
                                    .font(.caption)
                            }
                        }
            Button("Test Color API") {
                Task {
                    do {
                        let result = try await ColorAPIService.shared.getColorInfo(hex: "#FF5733")
                        print("✅ Success!")
                        print("Color name: \(result.name.value)")
                        print("Hex: \(result.hex.value)")
                        print("RGB: r=\(result.rgb.r), g=\(result.rgb.g), b=\(result.rgb.b)")
                    } catch ColorAPIError.invalidHexCode {
                        print("❌ Invalid hex code")
                    } catch ColorAPIError.invalidURL {
                        print("❌ Invalid URL")
                    } catch ColorAPIError.networkFailure(let statusCode) {
                        print("❌ Network failure: \(statusCode)")
                    } catch ColorAPIError.JSONdecodingFailure {
                        print("❌ JSON decoding failed")
                    } catch {
                        print("❌ Unknown error: \(error)")
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
