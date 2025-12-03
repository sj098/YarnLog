//
//  AddYarnView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 11/26/25.
//

import SwiftUI
import SwiftData

struct EditYarnView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var name: String = ""
    @State private var brand: String = ""
    @State private var yardageString: String = ""
    @State private var meterageString: String = ""
    @State private var weightString: String = ""
    @State private var yarnColor: String = ""
    @State private var fiberContent: String = ""
    @State private var thickness: String = ""
    @State private var quantityString: String = ""
    @State private var selectedColor: Color = .blue
    @State private var notes: String? = nil
    @State private var showError: Bool = false
    @State private var errorMessage: String = ""
    var yarn: YarnStash
    
    init(yarn: YarnStash) {
        self.yarn = yarn
        _name = State(initialValue: yarn.name)
        _brand = State(initialValue: yarn.brand)
        _yardageString = State(initialValue: {
            if let yardage = yarn.yardage {
                return String(yardage)
            }
            return ""
        }())
        _meterageString = State(initialValue: {
            if let meterage = yarn.meterage {
                return String(meterage)
            }
            return ""
        }())
        _weightString = State(initialValue: String(yarn.weight))
        _yarnColor = State(initialValue: yarn.yarnColor)
        _fiberContent = State(initialValue: yarn.fiberContent)
        _thickness = State(initialValue: yarn.thickness)
        _quantityString = State(initialValue: String(yarn.quantity))
        _selectedColor = State(initialValue: {
            if let hexCode = yarn.hexCode {
                return Color(hex: hexCode)
            }
            return .blue
        }())
        _notes = State(initialValue: yarn.notes)
    }
    
    var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !brand.trimmingCharacters(in: .whitespaces).isEmpty &&
        !yarnColor.trimmingCharacters(in: .whitespaces).isEmpty &&
        !fiberContent.trimmingCharacters(in: .whitespaces).isEmpty &&
        !thickness.trimmingCharacters(in: .whitespaces).isEmpty &&
        (Int(weightString) ?? 0) > 0 &&
        (Int(quantityString) ?? 0) > 0  &&
        ((Int(yardageString) ?? 0) > 0 || (Int(meterageString) ?? 0) > 0)
    }
    
    func displayError() {
        // show error
    }
    
    func saveYarn() {
        guard isFormValid else {
            return
        }
        let weightInt = Int(weightString) ?? 0
        let yardageInt = Int(yardageString)
        let meterageInt = Int(meterageString)
        let quantityInt = Int(quantityString) ?? 1
        let hexCode = selectedColor.toHex()
        yarn.name = name
        yarn.brand = brand
        yarn.yardage = yardageInt
        yarn.meterage = meterageInt
        yarn.weight = weightInt
        yarn.yarnColor = yarnColor
        yarn.fiberContent = fiberContent
        yarn.thickness = thickness
        yarn.quantity = quantityInt
        yarn.hexCode = hexCode
        yarn.notes = notes
        
        try? modelContext.save()
        dismiss()
    }
    
    var body: some View {
        NavigationStack {
            Text("*Required fields are marked with an asterisk**")
                .font(.footnote)
            Form {
                HStack {
                    Text("Yarn Name*: ")
                    TextField("Enter yarn name", text: $name)
                        .multilineTextAlignment(.trailing)
                }
                HStack {
                    Text("Yarn Brand*: ")
                    TextField("Enter yarn brand", text: $brand)
                        .multilineTextAlignment(.trailing)
                }
                HStack {
                    Text("Yardage: ")
                    TextField("Enter yardage", text: $yardageString)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                    Text(" yards")
                }
                HStack {
                    Text("Meterage: ")
                    TextField("Enter meterage", text: $meterageString)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                    Text(" meters")
                }
                HStack {
                    Text("Grams*: ")
                    TextField("Enter grams", text: $weightString)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                    Text(" grams")
                }
                HStack {
                    Text("Yarn Color*: ")
                    TextField("Enter yarn color", text: $yarnColor)
                        .multilineTextAlignment(.trailing)
                }
                
                HStack {
                    Text("Fiber Content*: ")
                    TextField("Enter fiber content", text: $fiberContent)
                        .multilineTextAlignment(.trailing)
                }
                HStack {
                    Text("Weight: ")
                    Picker("", selection: $thickness) {
                        ForEach(YarnThickness.allCases, id: \.self) { thickness in
                            Text(thickness.rawValue)
                                .tag(thickness.rawValue)
                        }
                    }
                }
                HStack {
                    Text("Quantity in Stash*: ")
                    TextField("Enter quantity", text: $quantityString)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                }
                VStack {
                    ColorPicker("Yarn color to display: ", selection: $selectedColor)
                    HStack {
                        Text("Hex: #\(selectedColor.toHex())")
                            .monospaced()
                            .foregroundColor(.secondary)
                        Spacer()
                        RoundedRectangle(cornerRadius: 8)
                            .fill(selectedColor)
                            .frame(width: 75, height: 75)
                    }
                }
                HStack(alignment: .top) {
                    Text("Notes: ")
                    TextEditor(text: Binding(
                        get: { notes ?? "" },
                        set: { notes = $0.isEmpty ? nil : $0 }
                    ))
                    .frame(height: 100)
                }
                
            }
            .navigationTitle("Edit \(yarn.name)")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveYarn()
                    }
                    .disabled(!isFormValid)
                }
            }
        }
    }
}

#Preview {
    EditYarnView(yarn: YarnStash.sample)
        .modelContainer(for: YarnStash.self)
}
