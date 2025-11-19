//
//  PatternDetailView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 11/17/25.
//

import SwiftUI

struct PatternDetailView: View {
    var pattern: Pattern
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                Text("Pattern: \(pattern.name)")
                    .font(.title2)
                    .bold()
                    .padding(2)
                InfoRowView(label: "Author: ", value: pattern.designer)
                InfoRowView(label: "Craft: ", value: pattern.craftDisplayName)
                InfoRowView(label: "Gauge: ", value: pattern.gauge ?? "N/A")
                InfoRowView(label: "Needles/Hooks: ", value: pattern.needles ?? "N/A")
                InfoRowView(label: "Yardage: ", value: pattern.yardage ?? "N/A")
                InfoRowView(label: "Notes: ", value: pattern.notesText)
            }
        }
        .navigationTitle("\(pattern.name)")
    }
}

#Preview {
    PatternDetailView(pattern: Pattern.sample)
}
