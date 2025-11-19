//
//  MeasurementUnit.swift
//  YarnLog
//
//  Created by Suvin Jeon on 11/19/25.
//

import Foundation

enum MeasurementUnit: String, CaseIterable {
    case yards = "yards"
    case meters = "meters"
    
    var displayName: String {
        rawValue
    }
}
