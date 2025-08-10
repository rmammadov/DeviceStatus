//
//  NetworkError.swift
//  DeviceStatus
//
//  Created by Rahman Mammadov on 09.08.2025.
//

// ================================
// MARK: - Services/Network/NetworkError.swift
// ================================

import Foundation

enum NetworkError: Error, LocalizedError {
    case invalidURL
    case invalidResponse(code: Int)
    case encodingError
    case unexpectedError(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return Strings.NetworkError.invalidURL
        case .invalidResponse(let code):
            return Strings.NetworkError.invalidResponse(code)
        case .encodingError:
            return Strings.NetworkError.encodingError
        case .unexpectedError(let message):
            return Strings.NetworkError.networkError(message)
        }
    }
}
