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
            return "Invalid server URL"
        case .invalidResponse(let code):
            return "Server error (Code: \(code))"
        case .encodingError:
            return "Failed to encode data"
        case .unexpectedError(let message):
            return "Network error: \(message)"
        }
    }
}
