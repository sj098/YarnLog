//
//  ColorAPIService.swift
//  YarnLog
//
//  Fetches color data from TheColorAPI
//  Explains the two main endpoints
//  Notes that it handles both color identification and schemes
//
//  Created by Suvin Jeon on 11/15/25.
//

import Foundation

class ColorAPIService {
    static let shared = ColorAPIService()
    private let baseURL = "https://www.thecolorapi.com"
    private let validModes = [
            "monochrome", "monochrome-dark", "monochrome-light",
            "analogic", "complement", "analogic-complement",
            "triad", "quad"
        ]
    
    private init() {}
}

extension ColorAPIService {
    private func validateHexCode(_ hex: String) throws -> String {
        let cleanedHex = hex.replacingOccurrences(of: "#", with: "").uppercased()
        guard cleanedHex.count == 3 || cleanedHex.count == 6 || cleanedHex.count == 8 else {
            throw ColorAPIError.invalidHexCode
        }
        let hexCharacters = CharacterSet(charactersIn: "0123456789ABCDEF")
        guard cleanedHex.rangeOfCharacter(from: hexCharacters.inverted) == nil else {
            throw ColorAPIError.invalidHexCode
        }
        return cleanedHex
    }
    
    private func buildURL(path: String, parameters: [URLQueryItem]) throws -> URL {
        guard var components = URLComponents(string: baseURL) else {
            throw ColorAPIError.invalidURL
        }
        components.path = path
        components.queryItems = parameters
        guard let url = components.url else {
            throw ColorAPIError.invalidURL
        }
        return url
    }
    
    private func executeRequestAndValidate(_ url: URL) async throws -> Data {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 10
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw ColorAPIError.networkFailure(response: 0)
        }
        guard http.statusCode == 200 else {
            throw ColorAPIError.networkFailure(response: http.statusCode)
        }
        
        return data
    }
    
    private func decodeJSON<T: Decodable>(_ data: Data, as type: T.Type) throws -> T {
        let decoder = JSONDecoder()
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw ColorAPIError.JSONDecodingFailure
        }
    }
    
    func getColorInfo(hex: String) async throws -> ColorIdentificationResponse {
        let cleanedHex = try validateHexCode(hex)
        
        let url = try buildURL(
            path: "/id",
            parameters: [URLQueryItem(name: "hex", value: cleanedHex)]
        )
        
        let data = try await executeRequestAndValidate(url)
        
        return try decodeJSON(data, as: ColorIdentificationResponse.self)
    }
    
    func getColorScheme(hex: String, mode: String, count: Int) async throws -> ColorSchemeResponse {
        let cleanedHex = try validateHexCode(hex)
        guard validModes.contains(mode) else {
            throw ColorAPIError.invalidMode
        }
        
        guard count >= 1 && count <= 10 else {
            throw ColorAPIError.invalidCount
        }
        
        let url = try buildURL(
            path: "/scheme",
            parameters: [
                URLQueryItem(name: "hex", value: cleanedHex),
                URLQueryItem(name: "mode", value: mode),
                URLQueryItem(name: "count", value: String(count))
            ]
        )
        
        let data = try await executeRequestAndValidate(url)
        
        return try decodeJSON(data, as: ColorSchemeResponse.self)
    }
}

enum ColorAPIError: Error {
    case invalidURL
    case networkFailure(response: Int)
    case JSONDecodingFailure
    case invalidHexCode
    case invalidMode
    case invalidCount
    
    var description: String {
            switch self {
            case .invalidURL:
                return "Unable to construct valid URL"
            case .networkFailure(let code):
                return "Network request failed with status code: \(code)"
            case .JSONDecodingFailure:
                return "Failed to decode JSON response"
            case .invalidHexCode:
                return "Hex code must be 3, 6, or 8 characters (0-9, A-F)"
            case .invalidMode:
                return "Invalid color scheme mode"
            case .invalidCount:
                return "Count must be between 1 and 10"
            }
        }
}
