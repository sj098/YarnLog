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

enum YarnStatus: String, Codable {
    case owned = "In Stash"
    case wish = "Wishlist"
    case need = "Need for Project"
    case used = "Used"
}

@Model
class YarnStash: Hashable {
    @Attribute(.unique) var id: UUID // unique ID for yarn entry
    var name: String // yarn name
    var brand: String // yarn maker name
    var dateAdded: Date // date yarn entry was added to app
    // var datePurchased: Date // date yarn was purchased?
    var yarnColor: String // yarn color
    var fiberContent: String // fiber content of yarn
    var weight: String // yarn weight
    var quantity: Float // quantity of yarn in stash
    var notes: String? // notes
    var photo: String? // photo of yarn
    var purchased: String? // where yarn was purchased
    var location: String? // where yarn currently is in physical stash
    var status: YarnStatus  // enum: owned, wishlist, used, needToBuy
    var hexCode: String? // hex code from ColorAPI
    var suggestedColor: String? // color name from ColorAPI
    
    @Transient var hexColor: Color {
        return Color.blue
    }
    @Transient var displayName: String {
        return "\(brand) \(name) - \(yarnColor)"
    }
    
    init(name: String, brand: String, dateAdded: Date, yarnColor: String, fiberContent: String, weight: String, quantity: Float, status: YarnStatus) {
        self.id = UUID()
        self.name = name
        self.brand = brand
        self.dateAdded = dateAdded
        self.yarnColor = yarnColor
        self.fiberContent = fiberContent
        self.weight = weight
        self.quantity = quantity
        self.status = status
    }
}

extension YarnStash {
    static var sample: YarnStash {
        YarnStash(
            name: "Cascade 220 Sport",
            brand: "Cascade Yarns",
            dateAdded: Date.now,
            yarnColor: "Blue",
            fiberContent: "100% Wool",
            weight: "Sport",
            quantity: 1.0,
            status: .owned)
    }
    static var samples: [YarnStash] {
        [YarnStash(
            name: "Cascade 220 Sport",
            brand: "Cascade Yarns",
            dateAdded: Date.now,
            yarnColor: "Blue",
            fiberContent: "100% Wool",
            weight: "Sport",
            quantity: 1.0,
            status: .wish),
         YarnStash(
            name: "Le Petit Lambswool",
            brand: "Biches et Buches",
            dateAdded: Date.now,
            yarnColor: "Grey",
            fiberContent: "100% Lambswool",
            weight: "Fingering",
            quantity: 2.0,
            status: .used),
         YarnStash(
            name: "Soft Silk Mohair",
            brand: "Knitting for Olive",
            dateAdded: Date.now,
            yarnColor: "Purple",
            fiberContent: "70% mohar, 30% silk",
            weight: "Lace",
            quantity: 3.0,
            status: .need)
        ]
    }
}

