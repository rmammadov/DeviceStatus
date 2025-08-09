//
//  NetworkServiceProtocol.swift
//  DeviceStatus
//
//  Created by Rahman Mammadov on 09.08.2025.
//

// ================================
// MARK: - Services/Network/NetworkServiceProtocol.swift
// ================================

protocol NetworkServiceProtocol {
    func sendBatteryData(_ data: BatteryData) async throws
}
