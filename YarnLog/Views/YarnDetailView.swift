//
//  YarnDetailView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 11/17/25.
//

import SwiftUI

struct YarnDetailView: View {
    var yarn: YarnStash
    
    var body: some View {
        VStack {
            Text("Yarn Name: \(yarn.name)")
                .font(.title)
        }
        .navigationTitle("\(yarn.name)")
    }
}

#Preview {
    YarnDetailView(yarn: YarnStash.sample)
}
