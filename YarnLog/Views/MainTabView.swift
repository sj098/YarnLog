//
//  MainTabView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 11/17/25.
//

import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            NavigationStack {
                StashView()
                
            }
            .tabItem {
                Label("Stash", systemImage: "cube.box.fill")
            }
            NavigationStack {
                ProjectsView()
                
            }
            .tabItem {
                Label("Projects", systemImage: "long.text.page.and.pencil.fill")
            }
            NavigationStack {
                PatternsView()
                
            }
            .tabItem {
                Label("My Patterns", systemImage: "book.fill")
            }
            NavigationStack {
                SettingsView()
                
            }
            .tabItem {
                Label("Settings", systemImage: "gearshape.fill")
            }
        }
    }
}

#Preview {
    MainTabView()
}
