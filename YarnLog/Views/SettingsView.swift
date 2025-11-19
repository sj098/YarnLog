//
//  SettingsView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 11/19/25.
//

import SwiftUI

struct SettingsView: View {
    @AppStorage("measurementUnit") private var measurementUnit = "yards"
    @AppStorage("stashSortOrder") private var stashSortOrder = "name"
    var body: some View {
        NavigationStack {
            Form {
                Section("Display Preferences") {
                    Picker("Measurement Unit", selection: $measurementUnit) {
                        Text("Yards").tag("yards")
                        Text("Meters").tag("meters")
                    }
                    
                    Picker("Sort Stash By", selection: $stashSortOrder) {
                        Text("Date Added").tag("date")
                        Text("Name").tag("name")
                        Text("Brand").tag("brand")
                        Text("Weight").tag("weight")
                        Text("Quantity").tag("quantity")
                    }
                }
                Section("About") {
                    HStack {
                        Text("App Version")
                        Spacer()
                        Text("1.0")
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("Developer")
                        Spacer()
                        Text("Suvin Jeon")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    SettingsView()
}
