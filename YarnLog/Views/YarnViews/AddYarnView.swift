//
//  AddYarnView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 11/26/25.
//

import SwiftUI
import SwiftData

enum YarnThickness: String, Codable, CaseIterable {
    case lace = "Lace"
    case fingering = "Fingering"
    case sport = "Sport"
    case dk = "DK"
    case worsted = "Worsted"
    case bulky = "Bulky"
    case superBulky = "Super Bulky"
    case jumbo = "Jumbo"
}

struct AddYarnView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var name: String = ""
    @State private var brand: String = ""
    @State private var lengthString: String = ""
    @State private var lengthUnit: String = "yards"
    @State private var weightString: String = ""
    @State private var yarnColor: String = ""
    @State private var fiberContent: String = ""
    @State private var thickness: String = ""
    @State private var quantityString: String = ""
    @State private var selectedColor: Color = .blue
    @State private var notes: String? = nil
    @State private var showError: Bool = false
    @State private var errorMessage: String = ""
    var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !brand.trimmingCharacters(in: .whitespaces).isEmpty &&
        !yarnColor.trimmingCharacters(in: .whitespaces).isEmpty &&
        !fiberContent.trimmingCharacters(in: .whitespaces).isEmpty &&
        !thickness.trimmingCharacters(in: .whitespaces).isEmpty &&
        (Int(weightString) ?? 0) > 0 &&
        (Int(quantityString) ?? 0) > 0  &&
        (Int(lengthString) ?? 0) > 0
    }
    
    func displayError() {
        // show error
    }
    
    func saveYarn() {
        guard isFormValid else {
            return
        }
        let weightInt = Int(weightString) ?? 0
        let lengthValue = Int(lengthString) ?? 0
        let yardageInt: Int?
        let meterageInt: Int?
        
        if lengthUnit == "yards" {
            yardageInt = lengthValue
            meterageInt = nil
        } else {
            yardageInt = nil
            meterageInt = lengthValue
        }
        let quantityInt = Int(quantityString) ?? 1
        let hexCode = selectedColor.toHex()
        let newYarn = YarnStash(
            name: name,
            brand: brand,
            yardage: yardageInt,
            meterage: meterageInt,
            weight: weightInt,
            dateAdded: Date.now,
            yarnColor: yarnColor,
            fiberContent: fiberContent,
            thickness: thickness,
            quantity: quantityInt
        )
        newYarn.hexCode = hexCode
        newYarn.notes = notes
        
        modelContext.insert(newYarn)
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
                    Text("Length*: ")
                    Spacer()
                        TextField("Enter length", text: $lengthString)
                            .keyboardType(.numberPad)
                            .frame(width: 100)
                        Picker("Unit", selection: $lengthUnit) {
                            Text("yd").tag("yards")
                            Text("m").tag("meters")
                        }
                        .frame(width: 75)
                        .pickerStyle(.segmented)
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
                    Text("Weight*: ")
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
            .navigationTitle("Add Yarn")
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
    AddYarnView()
        .modelContainer(for: YarnStash.self)
}
