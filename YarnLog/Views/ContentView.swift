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
            Text("Welcome to YarnLog!")
            Text("Coming soon...")
        }
    }
}

#Preview {
    ContentView()
}
