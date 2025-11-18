//
//  ProjectDetailView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 11/17/25.
//

import SwiftUI

struct ProjectDetailView: View {
    var project: Project
    
    var body: some View {
        VStack {
            Text("Project: \(project.name)")
                .font(.title)
        }
        .navigationTitle("\(project.name)")
    }
}

#Preview {
    ProjectDetailView(project: Project.sample)
}
