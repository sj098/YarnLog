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
        VStack {
            Text("Pattern: \(pattern.name)")
                .font(.title)
        }
        .navigationTitle("\(pattern.name)")
    }
}

#Preview {
    PatternDetailView(pattern: Pattern.sample)
}
