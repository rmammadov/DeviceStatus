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
        case .unknown: return Strings.Battery.unknown
        case .unplugged: return Strings.Battery.unplugged
        case .charging: return Strings.Battery.charging
        case .full: return Strings.Battery.full
        @unknown default: return Strings.Battery.unknown
        }
    }
}
