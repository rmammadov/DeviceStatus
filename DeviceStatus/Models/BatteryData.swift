//
//  BatteryData.swift
//  DeviceStatus
//
//  Created by Rahman Mammadov on 09.08.2025.
//

// ================================
// MARK: - Models/BatteryData.swift
// ================================

import Foundation
import UIKit

struct BatteryData: Codable {
    let deviceId: String
    let batteryLevel: Float
    let batteryState: String
    let timestamp: String
    let appVersion: String
    
    init() {
        self.deviceId = UIDevice.current.identifierForVendor?.uuidString ?? Strings.Device.unknownId
        self.batteryLevel = UIDevice.current.batteryLevel
        self.batteryState = UIDevice.current.batteryState.description
        self.timestamp = ISO8601DateFormatter().string(from: Date())
        self.appVersion = AppConstants.App.version
    }
}
