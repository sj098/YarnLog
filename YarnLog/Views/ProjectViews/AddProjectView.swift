//
//  AddProjectView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 11/28/25.
//

import SwiftUI
import SwiftData

struct AddProjectView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var name: String = ""
    @State private var patternName: String = ""
    @State private var needleSize: String = ""
    //@State private var yarns: YarnStash = nil
    @State private var projectGauge: String = ""
    @State private var gauge: String = ""
    @State private var size: String = ""
    @State private var status: ProjectStatus = .planned
    @State private var dateStarted: Date = Date.now
    @State private var dateEnded: Date = Date.now
    @State private var hasEndDate: Bool = false
    @State private var notes: String = ""

    var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    func displayError() {
        // show error
    }
    
    func saveProject() {
        guard isFormValid else {
            return
        }
        let newProject = Project(
        name: name,
        status: status,
        dateStarted: dateStarted
        )
        
        newProject.patternName = patternName.isEmpty ? nil : patternName
        newProject.needleSize = needleSize.isEmpty ? nil : needleSize
        newProject.projectGauge = projectGauge.isEmpty ? nil : projectGauge
        newProject.gauge = gauge.isEmpty ? nil : gauge
        newProject.size = size.isEmpty ? nil : size
        newProject.dateEnded = hasEndDate ? dateEnded : nil
        newProject.notes = notes.isEmpty ? nil : notes
        
        modelContext.insert(newProject)
        do {
            try modelContext.save()
        } catch {
        }
        dismiss()
    }
    
    var body: some View {
        NavigationStack {
            Text("*Required fields are marked with an asterisk**")
                .font(.footnote)
            Form {
                HStack {
                    Text("Project Name*: ")
                    TextField("Enter project name", text: $name)
                        .multilineTextAlignment(.trailing)
                }
                HStack {
                    Text("Pattern: ")
                    TextField("Enter pattern name", text: $patternName)
                        .multilineTextAlignment(.trailing)
                }
                HStack {
                    Text("Needle/Hook Size: ")
                    TextField("Enter needle/hook sizes", text: $needleSize)
                        .multilineTextAlignment(.trailing)
                }
                HStack {
                    Text("Project Gauge: ")
                    TextField("Enter project gauge", text: $projectGauge)
                        .multilineTextAlignment(.trailing)
                }
                HStack {
                    Text("My Gauge: ")
                    TextField("Enter your gauge", text: $gauge)
                        .multilineTextAlignment(.trailing)
                }
                HStack {
                    Text("Size: ")
                    TextField("Enter size", text: $size)
                        .multilineTextAlignment(.trailing)
                }
                HStack {
                    Text("Status: ")
                    Picker("", selection: $status) {
                        ForEach(ProjectStatus.allCases, id: \.self) { status in
                            Text(status.rawValue)
                                .tag(status)
                        }
                    }
                }
                HStack {
                    Text("Start Date: ")
                    DatePicker("", selection: $dateStarted,displayedComponents: .date)
                    .datePickerStyle(CompactDatePickerStyle())
                }
                VStack {
                    Toggle("Set end date?", isOn: $hasEndDate)
                    if hasEndDate {
                        DatePicker("", selection: $dateEnded, displayedComponents: .date)
                            .datePickerStyle(CompactDatePickerStyle())
                    }
                }
                HStack(alignment: .top) {
                    Text("Notes: ")
                    TextEditor(text: $notes)
                        .frame(height: 100)
                }
            }
            .navigationTitle("Add Project")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveProject()
                    }
                    .disabled(!isFormValid)
                }
            }
            
        }
    }
}

#Preview {
    AddProjectView()
        .modelContainer(for: Project.self)
}
