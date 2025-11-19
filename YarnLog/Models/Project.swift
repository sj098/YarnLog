//
//  Project.swift
//  YarnLog
//
//  Represents a single project in YarnLog
//
//  This model stores all relevant information about the project including the name, pattern, needle/hook size, yarns used, project and pattern gauge, size chosen, status, date started and ended, as well as the option to add a photo or notes
//
//  Created by Suvin Jeon on 11/13/25.
//

import Foundation
import SwiftData
import SwiftUI

enum ProjectStatus: String, Codable {
    case planned = "Planned"
    case inProgress = "In Progress"
    case onHold = "On Hold"
    case completed = "Completed"
    case frogged = "Frogged"
    
    var color: Color {
        switch self {
        case .planned: return .plannedColor
        case .inProgress: return .inProgressColor
        case .onHold: return .onHoldColor
        case .completed: return .completedColor
        case .frogged: return .froggedColor
        }
    }
    
    var icon: String {
            switch self {
            case .planned: return "calendar"
            case .inProgress: return "arrow.clockwise"
            case .onHold: return "pause.circle"
            case .completed: return "checkmark.circle.fill"
            case .frogged: return "scissors"
            }
        }
}


@Model
class Project: Hashable {
    var id: UUID // unique ID for project entry
    var name: String // project name
    var pattern: String? // pattern used for project
    var needleSize: Float // needle or hook size
    @Relationship(deleteRule: .nullify) var yarns: [YarnStash] // yarns project is made of
    var projectGauge: String? // gauge of project
    var gauge: String? // gauge of knitter/crocheter
    var size: String? // size chosen to make from pattern
    var status: ProjectStatus // status of project
    var dateStarted: Date? // dated project started
    var dateEnded: Date? // date project finished
    var photo: Data? // photo of project
    var notes: String? // any notes on the project
    
    @Transient var statusColor: Color {
        status.color
    }
    
    @Transient var daysWorked: Int {
        guard let start = dateStarted else { return 0 }
        
        let endDate: Date
        if let ended = dateEnded {
            endDate = ended
        } else if status == .inProgress || status == .onHold {
            endDate = Date.now
        } else {
            return 0  // Planned or frogged or on hold without dates
        }
        
        let seconds = endDate.timeIntervalSince(start)
        return max(Int(seconds / 86400), 0)
    }
    
    @Transient var isCompleted: Bool {
        status == .completed
    }
    
    @Transient var yarnCount: Int {
        yarns.count
    }
    
    @Transient var notesText: String {
        notes ?? ""
    }
    
    init(name: String, needleSize: Float, status: ProjectStatus, dateStarted: Date? = nil) {
        self.id = UUID()
        self.name = name
        self.needleSize = needleSize
        self.yarns = []
        self.status = status
        self.dateStarted = dateStarted ?? (status == .inProgress ? Date.now : nil)
    }
}

extension Project {
    static var sample: Project {
        Project(
            name: "Baguette Jacket",
            needleSize: 4.0,
            status: .inProgress,
            dateStarted: Date.now.addingTimeInterval(-604800) // 1 week ago
        )
    }
    
    static var samples: [Project] {
        [
            Project(
                name: "Gloves",
                needleSize: 5.0,
                status: .completed,
                dateStarted: Date.now.addingTimeInterval(-1209600) // 2 weeks ago
            ),
            Project(
                name: "Planned Cardigan",
                needleSize: 6.0,
                status: .planned
            ),
            Project(
                name: "On Hold Socks",
                needleSize: 2.5,
                status: .onHold,
                dateStarted: Date.now.addingTimeInterval(-259200) // 3 days ago
            ),
            Project(
                name: "Frogged Sweater",
                needleSize: 4.5,
                status: .frogged,
                dateStarted: Date.now.addingTimeInterval(-864000) // 10 days ago
            )
        ]
    }
}
