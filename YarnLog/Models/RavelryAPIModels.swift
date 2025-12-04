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
    let patterns: [PatternResult]
    
    struct PatternResult: Codable {
        let id: Int
        let name: String
        let firstPhoto: FirstPhoto?
        let designer: Designer
        let craft: Craft?
        let gauge: String?
        let rowGauge: String?
        let patternNeedleSizes: [PatternNeedleSizes]?
        let yardage: Int?
        let yardageMax: Int?
        
        struct FirstPhoto: Codable {
            let id: Int
            let squareURL: String
            
            enum CodingKeys: String, CodingKey {
                case id
                case squareURL = "square_url"
            }
        }
        
        struct Designer: Codable {
            let id: Int
            let name: String
        }
        
        struct Craft: Codable {
            let id: Int
            let name: String
        }
        
        struct PatternNeedleSizes: Codable {
            let metric: Float
        }
    }
}

struct RavelryPatternDetailResponse: Codable {
    let pattern: Pattern
    
    struct Pattern: Codable {
        let id: Int
        let name: String
        let craft: Craft?
        let patternAuthor: PatternAuthor?
        let photos: [Photos]?
        let gauge: Double?
        let gaugePattern: String?
        let rowGauge: Double?
        let patternNeedleSizes: [PatternNeedleSizes]?
        let yardage: Int?
        let yardageMax: Int?
        
        enum CodingKeys: String, CodingKey {
            case id
            case name
            case craft
            case patternAuthor = "pattern_author"
            case photos
            case gauge
            case gaugePattern = "gauge_pattern"
            case rowGauge = "row_gauge"
            case patternNeedleSizes = "pattern_needle_sizes"
            case yardage
            case yardageMax = "yardage_max"
        }
        
        struct Craft: Codable {
            let id: Int
            let name: String
        }
        
        struct PatternAuthor: Codable {
            let id: Int
            let name: String?
        }
        
        struct Photos: Codable {
            let id: Int?
            let squareURL: String?
            
            enum CodingKeys: String, CodingKey {
                case id
                case squareURL = "square_url"
            }
        }
        
        struct PatternNeedleSizes: Codable {
            let metric: Double?
        }
    }
}

extension RavelryPatternDetailResponse.Pattern {
    func toPatternModel() -> Pattern {
        let patternID = self.id
        let name = self.name
        let designer = self.patternAuthor?.name ?? "Unknown"
        let craft = self.craft.map { CraftType.fromRavelryID($0.id) } ?? .knitting
        let link = "https://www.ravelry.com/patterns/library/\(self.id)"
        let img = self.photos?.first?.squareURL
        let gauge: String?
        if let gaugeNum = self.gauge {
            if let pattern = self.gaugePattern {
                gauge = "\(gaugeNum) sts / 4\" in \(pattern)"
            } else {
                gauge = "\(gaugeNum) sts / 4\""
            }
        } else {
            gauge = nil
        }
        
        let needles: String?
        if let needleSizes = self.patternNeedleSizes, !needleSizes.isEmpty {
            let needleStrings = needleSizes.compactMap { size -> String? in
                guard let metric = size.metric else { return nil }
                return "\(metric) mm"
            }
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
            usedForProject: false,
            purchased: false,
            notes: nil
        )
    }
    func toSearchResult() -> RavelrySearchResponse.PatternResult {
        let firstPhoto: RavelrySearchResponse.PatternResult.FirstPhoto?
        if let photoArray = self.photos, let photo = photoArray.first, let photoId = photo.id, let url = photo.squareURL {
            firstPhoto = RavelrySearchResponse.PatternResult.FirstPhoto(
                id: photoId,
                squareURL: url
            )
        } else {
            firstPhoto = nil
        }
        
        let designer = RavelrySearchResponse.PatternResult.Designer(
            id: self.patternAuthor?.id ?? 0,
            name: self.patternAuthor?.name ?? "Unknown"
        )
        
        let craft: RavelrySearchResponse.PatternResult.Craft?
        if let craftInfo = self.craft {
            craft = RavelrySearchResponse.PatternResult.Craft(
                id: craftInfo.id,
                name: craftInfo.name
            )
        } else {
            craft = nil
        }
        
        let gaugeString: String?
        if let gaugeNum = self.gauge {
            gaugeString = "\(gaugeNum) sts"
        } else {
            gaugeString = nil
        }
        
        let rowGaugeString: String?
        if let rowGaugeNum = self.rowGauge {
            rowGaugeString = "\(rowGaugeNum) rows"
        } else {
            rowGaugeString = nil
        }
        
        let needles: [RavelrySearchResponse.PatternResult.PatternNeedleSizes]?
        if let sizes = self.patternNeedleSizes {
            needles = sizes.compactMap { size in
                guard let metric = size.metric else { return nil }
                return RavelrySearchResponse.PatternResult.PatternNeedleSizes(metric: Float(metric))
            }
        } else {
            needles = nil
        }
        
        return RavelrySearchResponse.PatternResult(
            id: self.id,
            name: self.name,
            firstPhoto: firstPhoto,
            designer: designer,
            craft: craft,
            gauge: gaugeString,
            rowGauge: rowGaugeString,
            patternNeedleSizes: needles,
            yardage: self.yardage,
            yardageMax: self.yardageMax
        )
    }
}

extension RavelrySearchResponse.PatternResult {
    func toPatternModel() -> Pattern {
        let patternID = self.id
        let name = self.name
        let designer = self.designer.name
        let link = "https://www.ravelry.com/patterns/library/\(self.id)"
        let img = self.firstPhoto?.squareURL
        let craft = CraftType.knitting 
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
