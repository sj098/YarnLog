//
//  AddProjectView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 11/28/25.
//

import SwiftUI
import SwiftData

struct EditProjectView: View {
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
    var project: Project
    
    init(project: Project) {
        self.project = project
        _name = State(initialValue: project.name)
        _patternName = State(initialValue: project.patternName ?? "")
        _needleSize = State(initialValue: project.needleSize ?? "")
        _projectGauge = State(initialValue: project.projectGauge ?? "")
        _gauge = State(initialValue: project.gauge ?? "")
        _size = State(initialValue: project.size ?? "")
        _status = State(initialValue: project.status)
        _dateStarted = State(initialValue: project.dateStarted ?? Date.now)
        _dateEnded = State(initialValue: project.dateEnded ?? Date.now)
        _hasEndDate = State(initialValue: project.dateEnded != nil)
        _notes = State(initialValue: project.notes ?? "")
    }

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
        project.name = name
        project.patternName = patternName.isEmpty ? nil : patternName
        project.needleSize = needleSize.isEmpty ? nil : needleSize
        project.projectGauge = projectGauge.isEmpty ? nil : projectGauge
        project.gauge = gauge.isEmpty ? nil : gauge
        project.size = size.isEmpty ? nil : size
        project.status = status
        project.dateStarted = dateStarted
        project.dateEnded = hasEndDate ? dateEnded : nil
        project.notes = notes.isEmpty ? nil : notes

        try? modelContext.save()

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
            .navigationTitle("Edit \(project.name)")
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
    EditProjectView(project: Project.sample)
        .modelContainer(for: Project.self)
}
