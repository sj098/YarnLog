//
//  RavelryAPIService.swift
//  YarnLog
//
//  Fetches pattern data from Ravelry API
//
//  Created by Suvin Jeon on 11/16/25.
//

import Foundation


class RavelryAPIService {
    static let shared = RavelryAPIService()
    private let baseURL = "https://api.ravelry.com"
    private init() {}
    
    private func getAuthorizationHeader() -> String {
        return RavelryCredentials.authorizationHeader
    }
    
    private func addAuthentication(to request: inout URLRequest) {
        request.setValue(getAuthorizationHeader(), forHTTPHeaderField: "Authorization")
    }
    
    private func executeAuthenticatedRequest(_ url: URL) async throws -> Data {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        addAuthentication(to: &request)
        request.timeoutInterval = 10
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw RavelryAPIError.networkFailure(response: 0)
        }
        switch httpResponse.statusCode {
        case 200:
            // 200 = Success! Everything worked. Continue to decode the data.
            break
        case 401:
            // 401 = Unauthorized. Wrong username/password.
            throw RavelryAPIError.authenticationFailure(response: 401)
        case 404:
            // 404 = Not Found. The endpoint doesn't exist (shouldn't happen).
            throw RavelryAPIError.notFound(response: 404)
        case 429:
            // 429 = Too Many Requests. We hit the rate limit.
            throw RavelryAPIError.rateLimitExceeded(response: 429)
        default:
            // Any other code = something went wrong
            throw RavelryAPIError.networkFailure(response: httpResponse.statusCode)
        }
        return data
    }
    
    private func buildRavelryURL(path: String, parameters: [URLQueryItem]) throws -> URL {
        guard var components = URLComponents(string: baseURL) else {
            throw RavelryAPIError.invalidURL
        }
        components.path = path
        components.queryItems = parameters
        guard let url = components.url else {
            throw RavelryAPIError.invalidURL
        }
        return url
    }
    
    private func decodeJSON<T: Decodable>(_ data: Data, as type: T.Type) throws -> T {
        let decoder = JSONDecoder()
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw RavelryAPIError.JSONDecodingFailure
        }
    }
    
    func searchPatterns(query: String) async throws -> RavelrySearchResponse {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuery.isEmpty else {
            throw RavelryAPIError.invalidSearchQuery
        }
        
        let url = try buildRavelryURL(
            path: "/patterns/search.json",
            parameters: [URLQueryItem(name: "query", value: trimmedQuery)]
        )
        
        let data = try await executeAuthenticatedRequest(url)
        
        return try decodeJSON(data, as: RavelrySearchResponse.self)
    }
    
    func getPatternDetail(patternID: Int) async throws -> RavelryPatternDetailResponse {
        guard patternID > 0 else {
            throw RavelryAPIError.invalidPatternID
        }
        
        // ✅ Make sure this is the correct path
        let url = try buildRavelryURL(
            path: "/patterns/\(patternID).json",  // Should be this format
            parameters: []
        )
        
        print("🌐 Fetching: \(url.absoluteString)")  // ✅ Debug - see actual URL
        
        let data = try await executeAuthenticatedRequest(url)
        
        // ✅ Debug: See what we got
        if let jsonString = String(data: data, encoding: .utf8) {
            print("📡 Response: \(jsonString.prefix(500))")  // First 500 chars
        }
        
        return try decodeJSON(data, as: RavelryPatternDetailResponse.self)
    }
}


enum RavelryAPIError: Error {
    case invalidURL
    case authenticationFailure(response: Int)
    case notFound(response: Int)
    case rateLimitExceeded(response: Int)
    case networkFailure(response: Int)
    case JSONDecodingFailure
    case invalidPatternID
    case invalidSearchQuery
    
    var description: String {
        switch self {
        case .invalidURL:
            return "Unable to construct valid URL"
        case .authenticationFailure(let code):
            return "Authentication failed (Status \(code)). Check your API credentials."
        case .notFound(let code):
            return "Pattern not found (Status \(code)). The pattern may not exist."
        case .rateLimitExceeded(let code):
            return "Rate limit exceeded (Status \(code)). Please wait and try again."
        case .networkFailure(let code):
            return "Network request failed with status code: \(code)"
        case .JSONDecodingFailure:
            return "Failed to decode JSON response"
        case .invalidPatternID:
            return "Invalid pattern ID"
        case .invalidSearchQuery:
            return "Invalid search query"
        }
    }
}
