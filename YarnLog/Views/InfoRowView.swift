//
//  InfoRowView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 11/18/25.
//

import SwiftUI

struct InfoRowView: View {
    var label: String
    var value: String
    
    var body: some View {
        HStack {
            Text("\(label): ")
                .foregroundColor(.secondary)
            Text("\(value)")
        }
    }
}

#Preview {
    InfoRowView(label: "Name", value: "Cascade Sport 220")
}
