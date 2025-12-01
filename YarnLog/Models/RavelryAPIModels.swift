//
//  RavelryAPIModels.swift
//  YarnLog
//
//  Contains Ravelry API response models
//
//  Created by Suvin Jeon on 11/16/25.
//

import Foundation

struct RavelrySearchResponse: Codable {
    let patterns: Patterns
    
    struct Patterns: Codable {
        let id: Int
        let name: String
        let firstPhoto: FirstPhoto?
        let designer: Designer
        
        struct FirstPhoto: Codable {
            let id: Int
            let squareURL: String
        }
        
        struct Designer: Codable {
            let id: Int
            let name: String
        }
    }
}

struct RavelryPatternDetailResponse: Codable {
    let pattern: Pattern
    
    struct Pattern: Codable {
        let id: Int
        let name: String
        let craft: Craft
        let patternAuthor: PatternAuthor
        let photos: Photos?
        let gauge: String?
        let rowGauge: String?
        let patternNeedleSizes: [PatternNeedleSizes]?
        let yardage: Int?
        let yardageMax: Int?
        
        struct Craft: Codable {
            let id: Int
            let name: String
        }
        
        struct PatternAuthor: Codable {
            let id: Int
            let name: String
        }
        
        struct Photos: Codable {
            let id: Int
            let squareURL: String
        }
        
        struct PatternNeedleSizes:Codable {
            let metric: Float
        }
    }
}

extension RavelryPatternDetailResponse.Pattern {
    func toPatternModel() -> Pattern {
        let patternID = self.id
        let name = self.name
        let designer = self.patternAuthor.name
        let craft = CraftType.fromRavelryID(self.craft.id)
        let link = "https://www.ravelry.com/patterns/library/\(self.id)"
        let img = self.photos?.squareURL
        let gauge: String?
        if let mainGauge = self.gauge, let rowGauge = self.rowGauge {
            gauge = "\(mainGauge), \(rowGauge)"
        } else {
            gauge = self.gauge ?? self.rowGauge
        }
        let needles: String?
        if let needleSizes = self.patternNeedleSizes {
            let needleStrings = needleSizes.map { "\($0.metric) mm" }
            needles = needleStrings.joined(separator: ", ")
        } else {
            needles = nil
        }
        let yardage: String?
        if let minYardage = self.yardage, let maxYardage = self.yardageMax {
            yardage = "\(minYardage) - \(maxYardage) yds"
        } else if let minYardage = self.yardage {
            yardage = "\(minYardage) yds"
        } else if let maxYardage = self.yardageMax {
            yardage = "\(maxYardage) yds"
        } else {
            yardage = nil
        }
        let usedForProject = false
        let purchased = false
        let notes: String? = nil
        
        return Pattern(
            patternID: patternID,
            name: name,
            designer: designer,
            craft: craft,
            link: link,
            img: img,
            gauge: gauge,
            needles: needles,
            yardage: yardage,
            usedForProject: usedForProject,
            purchased: purchased,
            notes: notes
        )
    }
}

extension RavelrySearchResponse.Patterns {
    func toPatternModel() -> Pattern {
        let patternID = self.id
        let name = self.name
        let designer = self.designer.name
        let link = "https://www.ravelry.com/patterns/library/\(self.id)"
        let img = self.firstPhoto?.squareURL
        let craft = CraftType.knitting  // Default assumption
        let gauge: String? = nil
        let needles: String? = nil
        let yardage: String? = nil
        let usedForProject = false
        let purchased = false
        let notes: String? = nil
        
        return Pattern(
            patternID: patternID,
            name: name,
            designer: designer,
            craft: craft,
            link: link,
            img: img,
            gauge: gauge,
            needles: needles,
            yardage: yardage,
            usedForProject: usedForProject,
            purchased: purchased,
            notes: notes
        )
    }
}

extension CraftType {
    static func fromRavelryID(_ ravelryID: Int) -> CraftType {
        switch ravelryID {
        case 1:
            return .crochet
        case 2:
            return .knitting
        default:
            return .knitting
        }
    }
}
