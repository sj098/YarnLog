//
//  EditPatternView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 12/1/25.
//

import SwiftUI
import SwiftData

struct EditPatternView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var name: String = ""
    @State private var designer: String = ""
    @State private var craft: CraftType = .knitting
    @State private var link: String = ""
    @State private var gauge: String = ""
    @State private var needles: String = ""
    @State private var yardage: String = ""
    @State private var usedForProject: Bool = false
    @State private var purchased: Bool = false
    @State private var notes: String = ""
    var pattern: Pattern
    
    init(pattern: Pattern) {
        self.pattern = pattern
        _name = State(initialValue: pattern.name)
        _designer = State(initialValue: pattern.designer)
        _craft = State(initialValue: pattern.craft)
        _link = State(initialValue: pattern.link)
        _gauge = State(initialValue: pattern.gauge ?? "")
        _needles = State(initialValue: pattern.needles ?? "")
        _yardage = State(initialValue: pattern.yardage ?? "")
        _usedForProject = State(initialValue: pattern.usedForProject)
        _purchased = State(initialValue: pattern.purchased)
        _notes = State(initialValue: pattern.notes ?? "")
    }
    
    var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !designer.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    func displayError() {
        // show error
    }
    
    func savePattern() {
        guard isFormValid else {
            return
        }
        pattern.name = name
        pattern.designer = designer
        pattern.craft = craft
        pattern.link = link
        pattern.gauge  = gauge.isEmpty ? nil : gauge
        pattern.needles = needles.isEmpty ? nil : needles
        pattern.yardage = yardage.isEmpty ? nil : yardage
        pattern.usedForProject = usedForProject
        pattern.purchased = purchased
        pattern.notes = notes.isEmpty ? nil : notes
        
        try? modelContext.save()
        
        dismiss()
    }
    
    var body: some View {
        NavigationStack {
            Text("*Required fields are marked with an asterisk**")
                .font(.footnote)
            Form {
                HStack {
                    Text("Pattern Name*: ")
                    TextField("Enter pattern name", text: $name)
                        .multilineTextAlignment(.trailing)
                }
                HStack {
                    Text("Designer Name*: ")
                    TextField("Enter designer name", text: $designer)
                        .multilineTextAlignment(.trailing)
                }
                HStack {
                    Text("Craft: ")
                    Picker("", selection: $craft) {
                        ForEach(CraftType.allCases, id: \.self) { craft in
                            Text(craft.rawValue)
                                .tag(craft)
                        }
                    }
                }
                HStack {
                    Text("Pattern Link*: ")
                    TextField("Enter ravelry link", text: $link)
                        .multilineTextAlignment(.trailing)
                }
                HStack {
                    Text("Pattern gauge: ")
                    TextField("Enter gauge", text: $gauge)
                        .multilineTextAlignment(.trailing)
                }
                HStack {
                    Text("Needle/Hook sizes: ")
                    TextField("Enter needle/hook sizes", text: $needles)
                        .multilineTextAlignment(.trailing)
                }
                HStack {
                    Text("Yardage/Meterage: ")
                    TextField("Enter yardage/meterage", text: $yardage)
                        .multilineTextAlignment(.trailing)
                }
                HStack {
                    Text("Used in a project?")
                    Spacer()
                    Text(usedForProject ? "Yes" : "No")
                        .foregroundColor(usedForProject ? .green : .secondary)
                    Toggle("", isOn: $usedForProject)
                }
                HStack {
                    Text("Purchased pattern?")
                    Spacer()
                    Text(purchased ? "Yes" : "No")
                        .foregroundStyle(purchased ? .green : .secondary)
                    Toggle("", isOn: $purchased)
                }
                
                HStack(alignment: .top) {
                    Text("Notes: ")
                    TextEditor(text: $notes)
                        .frame(height: 100)
                }
            }
            .navigationTitle("Edit \(pattern.name)")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        savePattern()
                    }
                    .disabled(!isFormValid)
                }
            }
        }
    }
}
#Preview {
    EditPatternView(pattern: Pattern.sample)
        .modelContainer(for: Pattern.self)
}
