//
//  AddPatternView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 11/30/25.
//

import SwiftUI
import SwiftData

struct AddPatternView: View {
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
    @State private var showRavelrySearch: Bool = false
    @State private var selectedRavelryPattern: RavelrySearchResponse.PatternResult?

    
    var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !designer.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    func savePattern() {
        guard isFormValid else {
            return
        }
        let newPattern = Pattern(
            patternID: nil,
            name: name,
            designer: designer,
            craft: craft,
            link: link,
            usedForProject: usedForProject,
            purchased: purchased
            )
        newPattern.gauge = gauge.isEmpty ? nil : gauge
        newPattern.needles = needles.isEmpty ? nil : needles
        newPattern.yardage = yardage.isEmpty ? nil : yardage
        newPattern.notes = notes.isEmpty ? nil : notes
        
        modelContext.insert(newPattern)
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
                VStack(alignment: .leading, spacing: 8) {
                    Text("Pattern Link*: ")
                    Spacer()
                    if link.isEmpty {
                        Button {
                            showRavelrySearch = true
                        } label: {
                            HStack {
                                Image(systemName: "magnifyingglass")
                                Text("Search Ravelry")
                            }
                        }
                    } else {
                        HStack {
                            Text(link)
                                .font(.caption)
                                .foregroundColor(.blue)
                                .lineLimit(1)
                            Spacer()
                            Button("Change") {
                                showRavelrySearch = true
                            }
                            .font(.caption)
                            .foregroundColor(.secondary)
                        }
                    }
                }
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
                        .labelsHidden()
                }
                HStack {
                    Text("Purchased pattern?")
                    Spacer()
                    Text(purchased ? "Yes" : "No")
                        .foregroundStyle(purchased ? .green : .secondary)
                    Toggle("", isOn: $purchased)
                        .labelsHidden()
                }
                
                HStack(alignment: .top) {
                    Text("Notes: ")
                    TextEditor(text: $notes)
                        .frame(height: 100)
                }
            }
            .navigationTitle("Add Pattern")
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
            .fullScreenCover(isPresented: $showRavelrySearch) {
                RavelrySearchView(selectedPattern: $selectedRavelryPattern)
                    .presentationDetents([.fraction(0.9)])
            }
            .onChange(of: selectedRavelryPattern?.id) { oldValue, newValue in
                if let pattern = selectedRavelryPattern {
                    name = pattern.name
                    designer = pattern.designer.name
                    link = "https://www.ravelry.com/patterns/library/\(pattern.id)"
                    
                    if let craftInfo = pattern.craft {
                        craft = CraftType.fromRavelryID(craftInfo.id)
                    }
                    if let mainGauge = pattern.gauge, let rowGauge = pattern.rowGauge {
                        gauge = "\(mainGauge), \(rowGauge)"
                    } else {
                        gauge = pattern.gauge ?? pattern.rowGauge ?? ""
                    }
                    if let needleSizes = pattern.patternNeedleSizes, !needleSizes.isEmpty {
                        let needleStrings = needleSizes.map { "\($0.metric) mm" }
                        needles = needleStrings.joined(separator: ", ")
                    }
                    if let minYardage = pattern.yardage, let maxYardage = pattern.yardageMax {
                        yardage = "\(minYardage) - \(maxYardage) yds"
                    } else if let minYardage = pattern.yardage {
                        yardage = "\(minYardage) yds"
                    } else if let maxYardage = pattern.yardageMax {
                        yardage = "\(maxYardage) yds"
                    }
                }
            }
        }
    }
}

#Preview {
    AddPatternView()
}
