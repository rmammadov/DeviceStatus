//
//  AppConstants.swift
//  DeviceStatus
//
//  Created by Rahman Mammadov on 09.08.2025.
//

// ================================
// MARK: - Constants/AppConstants.swift
// ================================

import Foundation

struct AppConstants {
    
    // MARK: - Network Configuration
    struct Network {
        static let baseURL = "https://jsonplaceholder.typicode.com/posts"
        static let userAgent = "DeviceStatusApp/1.0"
        static let contentType = "application/json"
        static let requestTimeout: TimeInterval = 10.0
        static let resourceTimeout: TimeInterval = 30.0
    }
    
    // MARK: - Collection Configuration
    struct Collection {
        static let intervalSeconds: TimeInterval = 2 * 60 // 2 minutes
        static let intervalMinutes: Int = Int(intervalSeconds / 60)
        static let backgroundTaskName = "DeviceStatusCollection"
        static let backgroundTaskIdentifier = "ua.codeteam.DeviceStatus.BatteryStatus"
    }
    
    // MARK: - UI Configuration
    struct UI {
        static let cardCornerRadius: CGFloat = 16
        static let buttonCornerRadius: CGFloat = 12
        static let cardPadding: CGFloat = 20
        static let buttonAnimation: Double = 0.2
        static let buttonScaleActive: CGFloat = 1.05
        static let buttonScaleInactive: CGFloat = 1.0
    }
    
    // MARK: - App Information
    struct App {
        static let name = "DeviceStatus"
        static let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        static let bundleIdentifier = Bundle.main.bundleIdentifier ?? "com.devicestatus.app"
    }
}
