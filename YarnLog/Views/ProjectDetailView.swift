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
        ScrollView {
            VStack {
                Text("Project: \(project.name)")
                    .font(.title2)
                    .bold()
                    .padding(2)
                InfoRowView(label: "Pattern", value: project.pattern ?? "")
                InfoRowView(label: "Needles", value: String(project.needleSize))
                InfoRowView(label: "Project Gauge", value: project.projectGauge ?? "")
                InfoRowView(label: "My Gauge", value: project.gauge ?? "")
                InfoRowView(label: "Size", value: project.size ?? "")
                InfoRowView(label: "Date Started", value: project.dateStarted?.formatted(.dateTime.month(.abbreviated).day().year()) ?? "")
                InfoRowView(label: "Date Ended", value: project.dateEnded?.formatted(.dateTime.month(.abbreviated).day().year()) ?? "")
                InfoRowView(label: "Status", value: project.status.rawValue)
            }
        }
        .navigationTitle("\(project.name)")
    }
}

#Preview {
    ProjectDetailView(project: Project.sample)
}
