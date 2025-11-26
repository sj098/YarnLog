//
//  YarnDetailView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 11/17/25.
//

import SwiftUI

struct YarnDetailView: View {
    @AppStorage("measurementUnit") private var measurementUnit = "yards"
    var yarn: YarnStash
    
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                Text("\(yarn.name)")
                    .font(.title2)
                    .bold()
                    .padding(2)
                InfoRowView(label: "Brand", value: yarn.brand)
                InfoRowView(label: "Length", value: yarn.displayLength(unit: measurementUnit))
                InfoRowView(label: "Weight", value: "\(String(yarn.weight)) grams")
                InfoRowView(label: "Total length in stash", value: yarn.displayTotalLength(unit: measurementUnit))
                InfoRowView(label: "Color", value: yarn.yarnColor)
                InfoRowView(label: "Fiber", value: yarn.fiberContent)
                InfoRowView(label: "Quantity in stash", value: String(yarn.quantity))
                InfoRowView(label: "Notes", value: yarn.notesText)
                    .padding(.bottom, 10)
                
                Divider()
                    .padding(.vertical, 8)
                
                if let hexCode = yarn.hexCode {
                    PaletteColorView(
                        hexCode: hexCode,
                        paletteMode: "analogic"
                    )
                } else {
                    VStack {
                        Text("No color set for this yarn")
                            .foregroundColor(.secondary)
                            .font(.caption)
                        Text("Add a hex code to generate palettes")
                            .foregroundColor(.secondary)
                            .font(.caption2)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)                }
            }
        }
        .navigationTitle("\(yarn.name)")
    }
}

#Preview {
    YarnDetailView(yarn: YarnStash.sample)
}
