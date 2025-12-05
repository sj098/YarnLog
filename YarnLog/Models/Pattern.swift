//
//  Pattern.swift
//  YarnLog
//
//  Represents a single pattern in the user's wishlist
//
//  This model stores all relevant information about the pattern including the name, designer, craft type, URL, image, gauge, needle/hook sizes, yardage, whether the pattern was used for a project, whether the pattern was purchased, and any notes the user wishes to add
//
//  Created by Suvin Jeon on 11/13/25.
//

import Foundation
import SwiftData
import SwiftUI

enum CraftType: String, Codable, CaseIterable, Identifiable {
    case knitting = "Knitting"
    case crochet = "Crochet"
    
    var id: String { self.rawValue }
    
    var displayName: String {
        return self.rawValue
    }
}

@Model
class Pattern: Hashable {
    var id: UUID // unique ID for project entry
    @Attribute(.unique) var patternID: Int? // Pattern ID from RavelryAPI
    var name: String // Pattern name from RavelryAPI
    var designer: String // Designer from RavelryAPI
    var craft: CraftType // crochet (1) or knitting (2) from RavelryAPI
    var link: String // permalink from RavelryAPI
    var img: String? // image from RavelryAPI
    var gauge: String? // gauge from RavelryAPI
    var needles: String? // needle size from RavelryAPI
    var yardage: String? // yardage from RaavelryAPI
    var usedForProject: Bool // true = pattern was used for a project, false = pattern was not started yet
    var purchased: Bool // whether pattern was purchased
    var notes: String? // notes about the pattern that user enters
    var photo: Data? // photo of pattern
    
    @Relationship(inverse: \Project.pattern) var projects: [Project]? // projects pattern is used in
    
    @Transient var craftDisplayName: String {
        switch craft {
        case .crochet: return "Crochet"
        case .knitting: return "Knitting"
        }
    }
    
    @Transient var notesText: String {
        notes ?? ""
    }
    
    init(patternID: Int?, name: String, designer: String, craft: CraftType, link: String, img: String? = nil, gauge: String? = nil, needles: String? = nil, yardage: String? = nil, usedForProject: Bool = false, purchased: Bool = false, notes: String? = nil, photo: Data? = nil) {
        self.id = UUID()
        self.patternID = patternID
        self.name = name
        self.designer = designer
        self.craft = craft
        self.link = link
        self.img = img
        self.gauge = gauge
        self.needles = needles
        self.yardage = yardage
        self.usedForProject = usedForProject
        self.purchased = purchased
        self.notes = notes
        self.photo = photo
    }
}

// MARK: - Sample Data
extension Pattern {
    static var sample: Pattern {
        Pattern(
            patternID: 12345,
            name: "Flax Sweater",
            designer: "Tin Can Knits",
            craft: .knitting,
            link: "https://www.ravelry.com/patterns/library/flax",
            img: "https://images4-g.ravelrycache.com/uploads/tincanknits/146818384/flax_medium.jpg",
            gauge: "20 sts = 4 inches",
            needles: "US 7 (4.5mm)",
            yardage: "800 yards"
        )
    }
    
    static var samples: [Pattern] {
        [
            Pattern(
                patternID: 12345,
                name: "Flax Sweater",
                designer: "Tin Can Knits",
                craft: .knitting,
                link: "https://www.ravelry.com/patterns/library/flax",
                gauge: "20 sts = 4 inches",
                needles: "US 7",
                yardage: "800 yards"
            ),
            Pattern(
                patternID: 67890,
                name: "Granny Square Blanket",
                designer: "Jane Smith",
                craft: .crochet,
                link: "https://www.ravelry.com/patterns/library/granny",
                yardage: "2000 yards",
                usedForProject: true,
                purchased: true
            ),
            Pattern(
                patternID: 11111,
                name: "Basic Socks",
                designer: "Vanilla Sock Co",
                craft: .knitting,
                link: "https://www.ravelry.com/patterns/library/socks",
                gauge: "32 sts = 4 inches",
                needles: "US 1 (2.25mm)"
            ),
            Pattern(
                patternID: 22222,
                name: "Easy Scarf",
                designer: "Beginner Patterns",
                craft: .knitting,
                link: "https://www.ravelry.com/patterns/library/scarf",
                usedForProject: true
            )
        ]
    }
}
