//
//  Strings.swift
//  DeviceStatus
//
//  Created by Rahman Mammadov on 09.08.2025.
//

// ================================
// MARK: - Helpers/Strings.swift
// ================================

import Foundation

struct Strings {
    
    // MARK: - App Information
    struct App {
        static let name = NSLocalizedString("app.name", comment: "App name")
    }
    
    // MARK: - UI Labels and Titles
    struct UI {
        static let batteryStatus = NSLocalizedString("ui.battery_status", comment: "Battery Status title")
        static let deviceStatus = NSLocalizedString("ui.device_status", comment: "Device Status title")
        static let currentBattery = NSLocalizedString("ui.current_battery", comment: "Current Battery label")
        static let collectionStatus = NSLocalizedString("ui.collection_status", comment: "Collection Status label")
        static let mode = NSLocalizedString("ui.mode", comment: "Mode label")
        static let dataSent = NSLocalizedString("ui.data_sent", comment: "Data Sent label")
        static let lastCollection = NSLocalizedString("ui.last_collection", comment: "Last Collection label")
        static let lastError = NSLocalizedString("ui.last_error", comment: "Last Error label")
    }
    
    // MARK: - Button Labels
    struct Button {
        static let startCollection = NSLocalizedString("button.start_collection", comment: "Start Collection button")
        static let stopCollection = NSLocalizedString("button.stop_collection", comment: "Stop Collection button")
    }
    
    // MARK: - Status Messages
    struct Status {
        static let active = NSLocalizedString("status.active", comment: "Active status")
        static let stopped = NSLocalizedString("status.stopped", comment: "Stopped status")
        static let continuousBackground = NSLocalizedString("status.continuous_background", comment: "Continuous Background mode")
        static let collectingSending = NSLocalizedString("status.collecting_sending", comment: "Collecting and sending status")
    }
    
    // MARK: - Battery States
    struct Battery {
        static let unknown = NSLocalizedString("battery.unknown", comment: "Unknown battery state")
        static let unplugged = NSLocalizedString("battery.unplugged", comment: "Unplugged battery state")
        static let charging = NSLocalizedString("battery.charging", comment: "Charging battery state")
        static let full = NSLocalizedString("battery.full", comment: "Full battery state")
        
        static func currentLevel(_ percentage: Int) -> String {
            return String(format: NSLocalizedString("battery.current_level", comment: "Current battery level"), percentage)
        }
    }
    
    // MARK: - Device Information
    struct Device {
        static let unknownId = NSLocalizedString("device.unknown_id", comment: "Unknown device ID")
    }
    
    // MARK: - Network Errors
    struct NetworkError {
        static let invalidURL = NSLocalizedString("error.invalid_url", comment: "Invalid URL error")
        static let encodingError = NSLocalizedString("error.encoding_error", comment: "Encoding error")
        
        static func invalidResponse(_ code: Int) -> String {
            return String(format: NSLocalizedString("error.invalid_response", comment: "Invalid response error"), code)
        }
        
        static func networkError(_ message: String) -> String {
            return String(format: NSLocalizedString("error.network_error", comment: "Network error"), message)
        }
        
        static func uploadFailed(_ message: String) -> String {
            return String(format: NSLocalizedString("error.upload_failed", comment: "Upload failed error"), message)
        }
    }
    
    // MARK: - Background Task Messages
    struct Background {
        static let taskExecuting = NSLocalizedString("background.task_executing", comment: "Background task executing")
        static let taskExpired = NSLocalizedString("background.task_expired", comment: "Background task expired")
        static let collectionCompleted = NSLocalizedString("background.collection_completed", comment: "Background collection completed")
        static let collectionFailed = NSLocalizedString("background.collection_failed", comment: "Background collection failed")
        static let refreshDisabled = NSLocalizedString("background.refresh_disabled", comment: "Background refresh disabled")
        static let tooManyRequests = NSLocalizedString("background.too_many_requests", comment: "Too many background requests")
        static let notPermitted = NSLocalizedString("background.not_permitted", comment: "Background not permitted")
        static let taskRegistrationFailedGeneric = NSLocalizedString("background.task_registration_failed_generic", comment: "Background task registration failed")
        
        static func taskRegistered(_ identifier: String) -> String {
            return String(format: NSLocalizedString("background.task_registered", comment: "Background task registered"), identifier)
        }
        
        static func taskRegistrationFailed(_ identifier: String) -> String {
            return String(format: NSLocalizedString("background.task_registration_failed", comment: "Background task registration failed"), identifier)
        }
        
        static func taskScheduled(_ minutes: Int) -> String {
            return String(format: NSLocalizedString("background.task_scheduled", comment: "Background task scheduled"), minutes)
        }
        
        static func schedulingFailed(_ error: String) -> String {
            return String(format: NSLocalizedString("background.scheduling_failed", comment: "Background task scheduling failed"), error)
        }
        
        static func schedulingFailedGeneric(_ error: String) -> String {
            return String(format: NSLocalizedString("background.scheduling_failed_generic", comment: "Background scheduling failed"), error)
        }
        
        static func taskError(_ error: String) -> String {
            return String(format: NSLocalizedString("background.task_error", comment: "Background task error"), error)
        }
        
        static func unknownError(_ error: String) -> String {
            return String(format: NSLocalizedString("background.unknown_error", comment: "Unknown background error"), error)
        }
    }
    
    // MARK: - Collection Messages
    struct Collection {
        static let starting = NSLocalizedString("collection.starting", comment: "Collection starting")
        static let started = NSLocalizedString("collection.started", comment: "Collection started")
        static let stopping = NSLocalizedString("collection.stopping", comment: "Collection stopping")
        static let stopped = NSLocalizedString("collection.stopped", comment: "Collection stopped")
        static let scheduledFailed = NSLocalizedString("collection.scheduled_failed", comment: "Scheduled collection failed")
        static let initialFailed = NSLocalizedString("collection.initial_failed", comment: "Initial collection failed")
    }
    
    // MARK: - App Lifecycle Messages
    struct Lifecycle {
        static let appBackground = NSLocalizedString("lifecycle.app_background", comment: "App entered background")
        static let appForeground = NSLocalizedString("lifecycle.app_foreground", comment: "App entering foreground")
    }
    
    // MARK: - Network Messages
    struct Network {
        static let noData = NSLocalizedString("network.no_data", comment: "No data")
        
        static func sendingData(_ url: String) -> String {
            return String(format: NSLocalizedString("network.sending_data", comment: "Sending data"), url)
        }
        
        static func payloadSize(_ size: Int) -> String {
            return String(format: NSLocalizedString("network.payload_size", comment: "Payload size"), size)
        }
        
        static func responseStatus(_ status: Int) -> String {
            return String(format: NSLocalizedString("network.response_status", comment: "Response status"), status)
        }
        
        static func responseData(_ data: String) -> String {
            return String(format: NSLocalizedString("network.response_data", comment: "Response data"), data)
        }
        
        static func uploadSuccess(_ count: Int) -> String {
            return String(format: NSLocalizedString("network.upload_success", comment: "Upload success"), count)
        }
        
        static func uploadFailed(_ error: String) -> String {
            return String(format: NSLocalizedString("network.upload_failed", comment: "Upload failed"), error)
        }
        
        static func networkError(_ error: String) -> String {
            return String(format: NSLocalizedString("network.error", comment: "Network error"), error)
        }
        
        static func unexpectedError(_ error: String) -> String {
            return String(format: NSLocalizedString("network.unexpected_error", comment: "Unexpected error"), error)
        }
    }
    
    // MARK: - Constants
    struct Constants {
        static let backgroundTaskName = NSLocalizedString("constants.background_task_name", comment: "Background task name")
        static let userAgent = NSLocalizedString("constants.user_agent", comment: "User agent")
        static let contentType = NSLocalizedString("constants.content_type", comment: "Content type")
    }
    
    // MARK: - Format Helpers
    struct Format {
        static func percentage(_ value: Int) -> String {
            return String(format: NSLocalizedString("format.percentage", comment: "Percentage format"), value)
        }
        
        static func count(_ value: Int) -> String {
            return String(format: NSLocalizedString("format.count", comment: "Count format"), value)
        }
    }
}
