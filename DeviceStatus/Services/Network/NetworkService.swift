//
//  NetworkService.swift
//  DeviceStatus
//
//  Created by Rahman Mammadov on 09.08.2025.
//

// ================================
// MARK: - Services/Network/NetworkService.swift
// ================================

import Foundation

class NetworkService: NetworkServiceProtocol {
    private let baseURL = AppConstants.Network.baseURL
    private let session: URLSession
    
    init() {
        // Configure session with timeout from constants
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = AppConstants.Network.requestTimeout
        config.timeoutIntervalForResource = AppConstants.Network.resourceTimeout
        self.session = URLSession(configuration: config)
    }
    
    func sendBatteryData(_ data: BatteryData) async throws {
        do {
            // Encode data to JSON
            let jsonData = try JSONEncoder().encode(data)
            
            // Apply Base64 encoding for basic data protection
            let base64EncodedData = jsonData.base64EncodedString()
            let protectedPayload = ["data": base64EncodedData]
            let finalPayload = try JSONSerialization.data(withJSONObject: protectedPayload)
            
            // Create request with proper error handling
            guard let url = URL(string: baseURL) else {
                throw NetworkError.invalidURL
            }
            
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue(AppConstants.Network.contentType, forHTTPHeaderField: "Content-Type")
            request.setValue(AppConstants.Network.userAgent, forHTTPHeaderField: "User-Agent")
            request.httpBody = finalPayload
            
            print(Strings.Network.sendingData(baseURL))
            print(Strings.Network.payloadSize(finalPayload.count))
            
            // Send request with detailed logging
            let (responseData, response) = try await session.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse {
                print(Strings.Network.responseStatus(httpResponse.statusCode))
                let responseString = String(data: responseData, encoding: .utf8) ?? Strings.Network.noData
                print(Strings.Network.responseData(responseString))
                
                // JSONPlaceholder returns 201 for POST requests, so accept both 200 and 201
                guard 200...299 ~= httpResponse.statusCode else {
                    throw NetworkError.invalidResponse(code: httpResponse.statusCode)
                }
            }
            
        } catch let error as NetworkError {
            print(Strings.Network.networkError(error.localizedDescription))
            throw error
        } catch {
            print(Strings.Network.unexpectedError(error.localizedDescription))
            throw NetworkError.unexpectedError(error.localizedDescription)
        }
    }
}
