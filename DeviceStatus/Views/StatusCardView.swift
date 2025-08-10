//
//  StatusCardView.swift
//  DeviceStatus
//
//  Created by Rahman Mammadov on 09.08.2025.
//

// ================================
// MARK: - Views/StatusCardView.swift
// ================================

import SwiftUI
import UIKit

struct StatusCardView: View {
    let isCollecting: Bool
    let collectionCount: Int
    let lastCollectionTime: Date?
    let lastError: String?
    
    // Current battery data - computed properties
    private var currentBatteryLevel: Float {
        UIDevice.current.batteryLevel
    }
    
    private var batteryState: UIDevice.BatteryState {
        UIDevice.current.batteryState
    }
    
    var body: some View {
        VStack(spacing: 16) {
            // Current Battery Status
            VStack(spacing: 8) {
                HStack {
                    Image(systemName: batteryIconName)
                        .foregroundColor(batteryColor)
                    Text(Strings.UI.currentBattery)
                        .font(.headline)
                }
                
                Text(Strings.Format.percentage(Int(currentBatteryLevel * 100)))
                    .font(.title)
                    .fontWeight(.bold)
                
                Text(batteryState.description.capitalized)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Divider()
            
            // Collection Status
            VStack(spacing: 12) {
                StatusRow(
                    icon: isCollecting ? "circle.fill" : "circle",
                    title: Strings.UI.collectionStatus,
                    value: isCollecting ? Strings.Status.active : Strings.Status.stopped,
                    color: isCollecting ? .green : .red
                )
                
                if isCollecting {
                    StatusRow(
                        icon: "arrow.clockwise",
                        title: Strings.UI.mode,
                        value: Strings.Status.continuousBackground,
                        color: .blue
                    )
                }
                
                StatusRow(
                    icon: "number",
                    title: Strings.UI.dataSent,
                    value: Strings.Format.count(collectionCount),
                    color: .purple
                )
                
                if let lastTime = lastCollectionTime {
                    StatusRow(
                        icon: "clock",
                        title: Strings.UI.lastCollection,
                        value: formatTime(lastTime),
                        color: .orange
                    )
                }
                
                if let error = lastError {
                    StatusRow(
                        icon: "exclamationmark.triangle",
                        title: Strings.UI.lastError,
                        value: error,
                        color: .red
                    )
                }
            }
        }
        .padding(20)
        .background(Color(.systemGray6))
        .cornerRadius(16)
        .padding(.horizontal, 20)
    }
    
    // MARK: - Helper Properties
    
    private var batteryIconName: String {
        if currentBatteryLevel <= 0.2 { return "battery.25" }
        if currentBatteryLevel <= 0.5 { return "battery.50" }
        if currentBatteryLevel <= 0.75 { return "battery.75" }
        return "battery.100"
    }
    
    private var batteryColor: Color {
        if currentBatteryLevel <= 0.2 { return .red }
        if currentBatteryLevel <= 0.5 { return .orange }
        return .green
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
