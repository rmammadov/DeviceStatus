//
//  UIDevice+BatteryState.swift
//  DeviceStatus
//
//  Created by Rahman Mammadov on 09.08.2025.
//

// ================================
// MARK: - Extensions/UIDevice+BatteryState.swift
// ================================

import UIKit

extension UIDevice.BatteryState {
    var description: String {
        switch self {
        case .unknown: return "unknown"
        case .unplugged: return "unplugged"
        case .charging: return "charging"
        case .full: return "full"
        @unknown default: return "unknown"
        }
    }
}
