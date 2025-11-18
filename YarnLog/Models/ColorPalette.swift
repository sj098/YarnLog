//
//  ColorPalette.swift
//  YarnLog
//
//  Represents a color palette generated from TheColorAPI
//
//  This model stores color schemes generated from yarn colors, including
//  the base color, palette mode (analogic, complement, etc.), and the
//  resulting array of hex codes for the scheme.
//
//  Created by Suvin Jeon on 11/14/25.
//

import Foundation
import SwiftData
import SwiftUI

@Model
class ColorPalette: Hashable {
    var id: UUID // id for color palette from TheColorAPI
    var baseHexCode: String // original yarn color that generated the palette
    var dateCreated: Date // date palette was generated
    var colorName: String // name of base color from TheColorAPI
    var mode: String // which color scheme mode was used
    var paletteHexCodes: [String] // array of hex codes returned in the scheme
    
    @Transient var firstColor: Color? {
        guard let firstHex = paletteHexCodes.first else { return nil }
        return Color(hex: firstHex)
    }

    @Transient var colorCount: Int {
        paletteHexCodes.count
    }

    @Transient var baseColor: Color {
        Color(hex: baseHexCode)
    }

    @Transient var modeDisplayName: String {
        mode.prefix(1).uppercased() + mode.dropFirst()
    }
    
    init(baseHexCode: String, dateCreated: Date, colorName: String, mode: String, paletteHexCodes: [String]) {
        self.id = UUID()
        self.baseHexCode = baseHexCode
        self.dateCreated = dateCreated
        self.colorName = colorName
        self.mode = mode
        self.paletteHexCodes = paletteHexCodes
    }
}

extension ColorPalette {
    static var sample: ColorPalette {
        ColorPalette(
            baseHexCode: "FF5733",
            dateCreated: Date.now,
            colorName: "Sunset Orange",
            mode: "analogic",
            paletteHexCodes: ["FF5733", "FF8C33", "FFC133", "FFE633", "D6FF33"]
        )
    }
    
    static var samples: [ColorPalette] {
        [
            ColorPalette(
                baseHexCode: "FF5733",
                dateCreated: Date.now,
                colorName: "Sunset Orange",
                mode: "analogic",
                paletteHexCodes: ["FF5733", "FF8C33", "FFC133", "FFE633", "D6FF33"]
            ),
            ColorPalette(
                baseHexCode: "4169E1",
                dateCreated: Date.now.addingTimeInterval(-86400),
                colorName: "Royal Blue",
                mode: "complement",
                paletteHexCodes: ["4169E1", "E1B941", "414DE1", "E14169"]
            ),
            ColorPalette(
                baseHexCode: "32CD32",
                dateCreated: Date.now.addingTimeInterval(-172800),
                colorName: "Lime Green",
                mode: "monochrome",
                paletteHexCodes: ["32CD32", "64D664", "96E096", "C8E9C8", "E4F4E4"]
            ),
            ColorPalette(
                baseHexCode: "9370DB",
                dateCreated: Date.now.addingTimeInterval(-259200),
                colorName: "Medium Purple",
                mode: "triad",
                paletteHexCodes: ["9370DB", "DB9370", "70DB93"]
            )
        ]
    }
}
