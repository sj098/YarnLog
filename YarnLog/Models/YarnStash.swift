//
//  YarnStash.swift
//  YarnLog
//
//  Represents a single type of yarn in the user's stash
//
//  This model stores all relevant information about the yarn including the name, brand, date added to YarnLog,color, fiber content, weight, quantity, notes, purchase location, physical stash location, and metadata from ColorAPI
//
//  Created by Suvin Jeon on 11/12/25.
//

import Foundation
import SwiftData
import SwiftUI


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

@Model
class YarnStash: Hashable {
    @Attribute(.unique) var id: UUID // unique ID for yarn entry
    var name: String // yarn name
    var brand: String // yarn maker name
    var yardage: Int? // yarn length in yards
    var meterage: Int? // yarn length in meters
    var weight: Int // yarn weight in grams
    var dateAdded: Date // date yarn was added to app
    // var datePurchased: Date // date yarn was purchased?
    var yarnColor: String // yarn color
    var fiberContent: String // fiber content of yarn
    var thickness: String // yarn weight
    var quantity: Int // quantity of yarn in stash
    var notes: String? // notes
    var photo: Data? // photo of yarn
    var hexCode: String? // hex code from ColorAPI
    var suggestedColor: String? // color name from ColorAPI
    @Relationship(inverse: \Project.yarns) var projects: [Project]? // projects yarn is used in
    
    @Transient var hexColor: Color {
        return Color.blue
    }
    
    @Transient var displayName: String {
        return "\(brand) \(name) - \(yarnColor)"
    }
    
    @Transient var yardMeter: String {
        if let yardage = self.yardage {
            return "\(yardage) yards"
        }
        if let meterage = self.meterage {
            return "\(meterage) meters"
        }
        return "Unknown yardage/meterage"
    }
    
    @Transient  var length: String {
        if let yardage = self.yardage {
            let value = yardage * quantity
            return "\(value) yards"
        }
        if let meterage = self.meterage {
            let value = meterage * quantity
            return "\(value) meters"
        }
        return "Unknown length"
    }
    
    @Transient var notesText: String {
        notes ?? ""
    }
    
    init(
        name: String,
        brand: String,
        yardage: Int? = nil,
        meterage: Int? = nil,
        weight: Int,
        dateAdded: Date,
        yarnColor: String,
        fiberContent: String,
        thickness: String,
        quantity: Int) {
            precondition(yardage != nil || meterage != nil,
                         "YarnStash must have at least yardage or meterage")
            self.id = UUID()
            self.name = name
            self.brand = brand
            self.yardage = yardage
            self.meterage = meterage
            self.weight = weight
            self.dateAdded = dateAdded
            self.yarnColor = yarnColor
            self.fiberContent = fiberContent
            self.thickness = thickness
            self.quantity = quantity
        }
}

extension YarnStash {
    func displayLength(unit: String) -> String {
        if unit == "meters" {
            if let meterage = self.meterage {
                return "\(meterage) meters"
            } else if let yardage = self.yardage {
                let meters = Int(Double(yardage) * 0.9144)
                return "\(meters) meters"
            }
        } else {
            if let yardage = self.yardage {
                return "\(yardage) yards"
            } else if let meterage = self.meterage {
                let yards = Int(Double(meterage) * 1.09361)
                return "\(yards) yards"
            }
        }
        return "Unknown length"
    }
    
    func displayTotalLength(unit: String) -> String {
        if unit == "meters" {
            if let meterage = self.meterage {
                let total = meterage * quantity
                return "\(total) meters"
            } else if let yardage = self.yardage {
                let total = yardage * quantity
                let meters = Int(Double(total) * 0.9144)
                return "\(meters) meters"
            }
        } else {
            if let yardage = self.yardage {
                let total = yardage * quantity
                return "\(total) yards"
            } else if let meterage = self.meterage {
                let total = meterage * quantity
                let yards = Int(Double(total) * 1.09361)
                return "\(yards) yards"
            }
        }
        return "Unknown length"
    }
    
    static var sample: YarnStash {
        let yarn = YarnStash(
            name: "Cascade 220 Sport",
            brand: "Cascade Yarns",
            yardage: 164,
            weight: 50,
            dateAdded: Date.now,
            yarnColor: "Blue",
            fiberContent: "100% Wool",
            thickness: "Sport",
            quantity: 1)
        yarn.hexCode = "4A90E2"
        return yarn
    }
    static var samples: [YarnStash] {
        let yarn1 = YarnStash(
            name: "Cascade 220 Sport",
            brand: "Cascade Yarns",
            yardage: 164,
            weight: 50,
            dateAdded: Date.now,
            yarnColor: "Blue",
            fiberContent: "100% Wool",
            thickness: "Sport",
            quantity: 1)
        yarn1.hexCode = "4A90E2"
        
        let yarn2 = YarnStash(
            name: "Le Petit Lambswool",
            brand: "Biches et Buches",
            yardage: 270,
            weight: 50,
            dateAdded: Date.now,
            yarnColor: "Grey",
            fiberContent: "100% Lambswool",
            thickness: "Fingering",
            quantity: 2)
        yarn2.hexCode = "808080"
        
        let yarn3 = YarnStash(
            name: "Soft Silk Mohair",
            brand: "Knitting for Olive",
            meterage: 225,
            weight: 25,
            dateAdded: Date.now,
            yarnColor: "Purple",
            fiberContent: "70% mohar, 30% silk",
            thickness: "Lace",
            quantity: 3)
        yarn3.hexCode = "9B59B6"
        
        return [yarn1, yarn2, yarn3]
    }
}

