//
//  BatteryDataService.swift
//  DeviceStatus
//
//  Created by Rahman Mammadov on 09.08.2025.
//

// ================================
// MARK: - Services/Battery/BatteryDataService.swift
// ================================

import Foundation
import UIKit
import Combine
import BackgroundTasks // For iOS 13+ background execution

class BatteryDataService: BatteryDataServiceProtocol {
    @Published var isCollecting = false
    @Published var lastCollectionTime: Date?
    @Published var collectionCount = 0
    @Published var lastError: String?
    
    private let networkService: NetworkServiceProtocol
    private var timer: Timer?
    private var backgroundTaskID: UIBackgroundTaskIdentifier = .invalid
    
    // Collection interval from constants
    private let collectionInterval: TimeInterval = AppConstants.Collection.intervalSeconds
    
    // Background task identifier from constants
    static let backgroundTaskIdentifier = AppConstants.Collection.backgroundTaskIdentifier
    
    init(networkService: NetworkServiceProtocol = NetworkService()) {
        self.networkService = networkService
        setupBatteryMonitoring()
        setupBackgroundTasks()
    }
    
    deinit {
        stopCollection()
    }
    
    // MARK: - Public Methods
    
    func startCollection() {
        guard !isCollecting else { return }
        
        print("📊 Starting continuous battery data collection...")
        
        DispatchQueue.main.async {
            self.isCollecting = true
            self.lastError = nil
        }
        
        // Start continuous background collection immediately
        startContinuousCollection()
        
        // Schedule background app refresh
        scheduleBackgroundRefresh()
        
        print("📊 Battery data collection started (collecting every \(AppConstants.Collection.intervalMinutes) minutes)")
        print("🔋 Current battery level: \(Int(UIDevice.current.batteryLevel * 100))%")
        print("🔄 Status: ACTIVE - Collecting and sending data continuously")
    }
    
    func stopCollection() {
        guard isCollecting else { return }
        
        print("🛑 Stopping battery data collection...")
        
        timer?.invalidate()
        timer = nil
        
        DispatchQueue.main.async {
            self.isCollecting = false
        }
        
        endBackgroundTask()
        
        print("📊 Battery data collection stopped")
        print("🔄 Status: INACTIVE - No longer collecting data")
    }
    
    // MARK: - Private Methods
    
    private func setupBatteryMonitoring() {
        // Enable battery monitoring to get accurate battery data
        UIDevice.current.isBatteryMonitoringEnabled = true
    }
    
    private func setupBackgroundTasks() {
        // Register background task for iOS 13+
        if #available(iOS 13.0, *) {
            BGTaskScheduler.shared.register(
                forTaskWithIdentifier: Self.backgroundTaskIdentifier,
                using: nil
            ) { task in
                self.handleBackgroundTask(task as! BGAppRefreshTask)
            }
        }
    }
    
    private func startContinuousCollection() {
        // Collect and send data immediately
        Task {
            await collectAndSendData()
        }
        
        // Set up timer for continuous collection
        timer = Timer.scheduledTimer(withTimeInterval: collectionInterval, repeats: true) { [weak self] _ in
            Task {
                await self?.collectAndSendData()
            }
        }
        
        // Ensure timer works in background
        if let timer = timer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }
    
    private func collectAndSendData() async {
        // Only collect if actively collecting
        guard isCollecting else {
            print("⏸️ Collection paused - not sending data")
            return
        }
        
        // Start background task to ensure completion even if app goes to background
        beginBackgroundTask()
        
        do {
            let batteryData = BatteryData()
            print("🔋 Collecting battery data: \(Int(batteryData.batteryLevel * 100))% (\(batteryData.batteryState))")
            
            try await networkService.sendBatteryData(batteryData)
            
            // Update UI on main thread
            await MainActor.run {
                self.collectionCount += 1
                self.lastCollectionTime = Date()
                self.lastError = nil
                
                // Force UI update
                self.objectWillChange.send()
            }
            
            print("✅ Battery data sent successfully (#\(self.collectionCount))")
            print("📡 Next collection in \(AppConstants.Collection.intervalMinutes) minutes")
            
        } catch {
            await MainActor.run {
                self.lastError = error.localizedDescription
                
                // Force UI update
                self.objectWillChange.send()
            }
            print("❌ Failed to send battery data: \(error.localizedDescription)")
            
            // Continue collection despite errors
            print("🔄 Will retry on next collection cycle")
        }
        
        endBackgroundTask()
    }
    
    // MARK: - Background App Refresh (iOS 13+)
    
    private func scheduleBackgroundRefresh() {
        guard #available(iOS 13.0, *) else { return }
        
        let request = BGAppRefreshTaskRequest(identifier: Self.backgroundTaskIdentifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: collectionInterval)
        
        do {
            try BGTaskScheduler.shared.submit(request)
            print("🔄 Background refresh scheduled")
        } catch {
            print("❌ Could not schedule background refresh: \(error)")
        }
    }
    
    @available(iOS 13.0, *)
    private func handleBackgroundTask(_ task: BGAppRefreshTask) {
        print("🌙 Background task executing...")
        
        // Schedule next background refresh
        scheduleBackgroundRefresh()
        
        task.expirationHandler = {
            task.setTaskCompleted(success: false)
        }
        
        Task {
            if isCollecting {
                await collectAndSendData()
            }
            task.setTaskCompleted(success: true)
        }
    }
    
    // MARK: - Background Task Management
    
    private func beginBackgroundTask() {
        endBackgroundTask() // End any existing task first
        
        backgroundTaskID = UIApplication.shared.beginBackgroundTask(withName: AppConstants.Collection.backgroundTaskName) {
            // Called if the system needs to terminate the background task
            print("⚠️ Background task expired, ending gracefully")
            self.endBackgroundTask()
        }
    }
    
    private func endBackgroundTask() {
        if backgroundTaskID != .invalid {
            UIApplication.shared.endBackgroundTask(backgroundTaskID)
            backgroundTaskID = .invalid
        }
    }
}
