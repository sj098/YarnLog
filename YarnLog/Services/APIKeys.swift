//
//  APIKeys.swift
//  YarnLog
//
//  API credentials for external services
//  included in .gitignore - will never be committed
//
//  Created by Suvin Jeon on 11/16/25.
//

import Foundation

struct RavelryCredentials {
    static let username = "read-b0ea585565aecfc62ddd7531a906ca98"
    static let password = "Mo9VCwMXJ6c+g0wcoUifeMKgrNPr8UdsQtsEmPYW"
    
    static var encodedCredentials: String {
            let credentials = "\(username):\(password)"
            let credentialsData = credentials.data(using: .utf8)!
            return credentialsData.base64EncodedString()
        }
    
    static var authorizationHeader: String {
            return "Basic \(encodedCredentials)"
        }
}
