//
//  ColorAPIModels.swift
//  YarnLog
//
//  Response models for TheColorAPI endpoints
//
//  Created by Suvin Jeon on 11/15/25.
//

import Foundation

struct ColorIdentificationResponse: Codable {
    let hex: ColorHex
    let rgb: ColorRGB
    let name: ColorName
    let image: ColorImage
    
    struct ColorHex: Codable {
        let value: String
        let clean: String
    }
    
    struct ColorRGB: Codable {
        let fraction: RGBFraction
        let r: Int
        let g: Int
        let b: Int
        let value: String
    }
    
    struct RGBFraction: Codable {
        let r: Double
        let g: Double
        let b: Double
    }
    
    struct ColorName: Codable {
        let value: String
        let closestNamedHex: String
        let exactMatchName: Bool
        let distance: Double
        
        enum CodingKeys: String, CodingKey {
                case value
                case closestNamedHex = "closest_named_hex"
                case exactMatchName = "exact_match_name"
                case distance
            }
    }
    
    struct ColorImage: Codable {
        let bare: String
        let named: String
    }
}

struct ColorSchemeResponse: Codable {
    let mode: String
    let count: Int
    let colors: [ColorIdentificationResponse]
}
