//
//  Untitled.swift
//  DeviceStatus
//
//  Created by Rahman Mammadov on 09.08.2025.
//

import Foundation

// ================================
// MARK: - Services/Battery/BatteryDataServiceProtocol.swift
// ================================

protocol BatteryDataServiceProtocol: ObservableObject {
    var isCollecting: Bool { get }
    var lastCollectionTime: Date? { get }
    var collectionCount: Int { get }
    var lastError: String? { get }
    
    func startCollection()
    func stopCollection()
}
