//
//  PaletteColorView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 11/19/25.
//

import SwiftUI

struct PaletteColorView: View {
    var hexCode: String
    var paletteMode: String
    var count: Int? = 5
    var allowEditing: Bool = true
    
    @State var fetchedPaletteData: ColorSchemeResponse? = nil
    @State var loadingStatus: Bool = false
    @State var error: String? = nil
    @State var currentHex: String? = nil
    @State private var currentMode: String
    @State private var colorCount: Int
    
    static var paletteModes = [
        "monochrome",
        "monochrome-dark",
        "monochrome-light",
        "analogic",
        "complement",
        "analogic-complement",
        "triad",
        "quad"
    ]
    
    private func generatePalette() {
        loadingStatus = true
        error = nil
        
        Task {
            do {
                let palette = try await ColorAPIService.shared.getColorScheme(hex: hexCode, mode: currentMode, count: colorCount)
                await MainActor.run {
                    self.fetchedPaletteData = palette
                    self.loadingStatus = false
                }
            } catch {
                await MainActor.run {
                    self.error = "Failed to generate palette"
                    self.loadingStatus = false
                }
            }
        }
    }
    
    
    private func paletteDisplay(palette: ColorSchemeResponse) -> some View {
        let allColors = [hexCode] + palette.colors.map { $0.hex.clean }
        
        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 0) {
                Color(hex: hexCode)
                    .frame(maxWidth: .infinity)
                ForEach(palette.colors.indices, id: \.self) { index in
                    Color(hex: palette.colors[index].hex.clean)
                        .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 60)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
            )
            
            HStack(spacing: 0) {
                ForEach(allColors.indices, id: \.self) { index in
                    Text("#\(allColors[index])")
                        .font(.system(size: 10).monospaced())
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }
    
    init(
        hexCode: String,
        paletteMode: String = "analogic",
        allowEditing: Bool = true) {
            self.hexCode = hexCode
            self.paletteMode = paletteMode
            self.allowEditing = allowEditing
            self._currentMode = State(initialValue: paletteMode)
            self._colorCount = State(initialValue: 5)
        }
    
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Color Palette")
                    .font(.headline)
                Spacer()
                if loadingStatus {
                    ProgressView()
                        .scaleEffect(0.8)
                }
            }
            HStack {
                Text("Base Color: ")
                VStack(spacing: 4) {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(Color(hex: hexCode))
                        .frame(width: 50, height: 50)
                        .overlay(
                            RoundedRectangle(cornerRadius: 5)
                                .stroke(.gray, lineWidth: 2))
                    Text(hexCode)
                        .font(.caption .monospaced())
                        .foregroundColor(.secondary)
                }
            }
            HStack {
                Text("Palette Mode: ")
                Picker("Palette Mode", selection: $currentMode) {
                    Text("Monochrome").tag("monochrome")
                    Text("Monochrome Dark").tag("monochrome-dark")
                    Text("Monochrome Light").tag("monochrome-light")
                    Text("Analogic").tag("analogic")
                    Text("Complement").tag("complement")
                    Text("Analogic Complement").tag("analogic-complement")
                    Text("Triad").tag("triad")
                    Text("Quad").tag("quad")
                }
                .pickerStyle(.menu)
                .onChange(of: currentMode) { _, newMode in
                    // ✅ Auto-set color count based on mode
                    if newMode == "triad" {
                        colorCount = 3
                    } else if newMode == "quad" {
                        colorCount = 4
                    }
                    generatePalette()
                }
            }
            HStack {
                Text("Colors (1-10): ")
                Spacer()
                Stepper("\(colorCount) color(s)", value: $colorCount, in: 1...10)
                    .disabled(currentMode == "triad" || currentMode == "quad")
                    .onChange(of: colorCount) { _, _ in
                        generatePalette()
                    }
            }
            if let errorMessage = error {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .font(.caption)
            } else if let palette = fetchedPaletteData {
                paletteDisplay(palette: palette)
            } else if !loadingStatus {
                Text("Waiting to generate palette...")
                    .foregroundColor(.secondary)
                    .font(.caption)
            }
        }
        .onAppear {
            generatePalette()
        }
        .onChange(of: hexCode) { _, _ in
            generatePalette()
        }
    }
    
}

#Preview {
    PaletteColorView(
        hexCode: "FF0000",
        paletteMode: "analogic"
    )
}
