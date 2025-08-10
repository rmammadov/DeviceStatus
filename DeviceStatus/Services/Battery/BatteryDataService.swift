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
import Combine
import UIKit
import BackgroundTasks

class BatteryDataService: ObservableObject {
    // MARK: - Published Properties
    @Published var isCollecting: Bool = false
    @Published var lastCollectionTime: Date?
    @Published var collectionCount: Int = 0
    @Published var lastError: String?
    
    // MARK: - Private Properties
    private var collectionTimer: Timer?
    private var backgroundTask: UIBackgroundTaskIdentifier = .invalid
    private let networkService = NetworkService()
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupBackgroundTaskRegistration()
        setupNotifications()
    }
    
    deinit {
        stopCollection()
        removeNotifications()
    }
    
    // MARK: - Notification Setup
    
    private func setupNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appDidEnterBackground),
            name: UIApplication.didEnterBackgroundNotification,
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appWillEnterForeground),
            name: UIApplication.willEnterForegroundNotification,
            object: nil
        )
    }
    
    private func removeNotifications() {
        NotificationCenter.default.removeObserver(self)
    }
    
    @objc private func appDidEnterBackground() {
        handleAppDidEnterBackground()
    }
    
    @objc private func appWillEnterForeground() {
        handleAppWillEnterForeground()
    }
    
    // MARK: - Background Task Setup
    
    private func setupBackgroundTaskRegistration() {
        let success = BGTaskScheduler.shared.register(
            forTaskWithIdentifier: AppConstants.Collection.backgroundTaskIdentifier,
            using: nil
        ) { [weak self] task in
            self?.handleBackgroundTask(task as! BGAppRefreshTask)
        }
        
        if success {
            print(Strings.Background.taskRegistered(AppConstants.Collection.backgroundTaskIdentifier))
        } else {
            print(Strings.Background.taskRegistrationFailed(AppConstants.Collection.backgroundTaskIdentifier))
            DispatchQueue.main.async {
                self.lastError = Strings.Background.taskRegistrationFailedGeneric
            }
        }
    }
    
    private func handleBackgroundTask(_ task: BGAppRefreshTask) {
        print(Strings.Background.taskExecuting)
        
        task.expirationHandler = {
            print(Strings.Background.taskExpired)
            task.setTaskCompleted(success: false)
        }
        
        // Perform one battery collection in background
        Task {
            let success = await performSingleCollectionAsync()
            print(success ? Strings.Background.collectionCompleted : Strings.Background.collectionFailed)
            
            // Schedule next background task before completing
            self.scheduleBackgroundRefresh()
            task.setTaskCompleted(success: success)
        }
    }
    
    private func scheduleBackgroundRefresh() {
        // Cancel any existing requests first
        BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: AppConstants.Collection.backgroundTaskIdentifier)
        
        let request = BGAppRefreshTaskRequest(identifier: AppConstants.Collection.backgroundTaskIdentifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: AppConstants.Collection.intervalSeconds)
        
        do {
            try BGTaskScheduler.shared.submit(request)
            let minutes = Int(AppConstants.Collection.intervalSeconds / 60)
            print(Strings.Background.taskScheduled(minutes))
        } catch {
            let errorMessage: String
            if let bgError = error as? BGTaskScheduler.Error {
                switch bgError.code {
                case .unavailable:
                    errorMessage = Strings.Background.refreshDisabled
                case .tooManyPendingTaskRequests:
                    errorMessage = Strings.Background.tooManyRequests
                case .notPermitted:
                    errorMessage = Strings.Background.notPermitted
                @unknown default:
                    errorMessage = Strings.Background.taskError(bgError.localizedDescription)
                }
            } else {
                errorMessage = Strings.Background.unknownError(error.localizedDescription)
            }
            
            print(Strings.Background.schedulingFailed(errorMessage))
            DispatchQueue.main.async {
                self.lastError = Strings.Background.schedulingFailedGeneric(errorMessage)
            }
        }
    }
    
    // MARK: - Collection Control
    
    func startCollection() {
        guard !isCollecting else { return }
        
        print(Strings.Collection.starting)
        
        isCollecting = true
        lastError = nil
        
        // Start foreground timer
        startForegroundTimer()
        
        // Schedule background tasks for when app goes to background
        scheduleBackgroundRefresh()
        
        // Perform first collection immediately
        Task {
            let success = await performSingleCollectionAsync()
            if !success {
                print(Strings.Collection.initialFailed)
            }
        }
        
        print(Strings.Collection.started)
    }
    
    func stopCollection() {
        guard isCollecting else { return }
        
        print(Strings.Collection.stopping)
        
        isCollecting = false
        
        // Stop foreground timer
        collectionTimer?.invalidate()
        collectionTimer = nil
        
        // Cancel background tasks
        BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: AppConstants.Collection.backgroundTaskIdentifier)
        
        // End any running background task
        if backgroundTask != .invalid {
            UIApplication.shared.endBackgroundTask(backgroundTask)
            backgroundTask = .invalid
        }
        
        print(Strings.Collection.stopped)
    }
    
    // MARK: - Timer Management
    
    private func startForegroundTimer() {
        collectionTimer = Timer.scheduledTimer(withTimeInterval: AppConstants.Collection.intervalSeconds, repeats: true) { [weak self] _ in
            Task {
                let success = await self?.performSingleCollectionAsync() ?? false
                if !success {
                    print(Strings.Collection.scheduledFailed)
                }
            }
        }
    }
    
    // MARK: - Data Collection (Async Version)
    
    @MainActor private func performSingleCollectionAsync() async -> Bool {
        // Start background task to ensure completion even if app backgrounds
        backgroundTask = await UIApplication.shared.beginBackgroundTask(withName: "BatteryCollection") {
            // Handle expiration
            if self.backgroundTask != .invalid {
                UIApplication.shared.endBackgroundTask(self.backgroundTask)
                self.backgroundTask = .invalid
            }
        }
        
        defer {
            // Always end background task when done
            if backgroundTask != .invalid {
                UIApplication.shared.endBackgroundTask(backgroundTask)
                backgroundTask = .invalid
            }
        }
        
        // Enable battery monitoring
        UIDevice.current.isBatteryMonitoringEnabled = true
        
        // Get current battery data
        let batteryData = getCurrentBatteryData()
        
        // Log current status
        let batteryPercentage = Int(batteryData.batteryLevel * 100)
        print(Strings.Battery.currentLevel(batteryPercentage))
        print(Strings.Status.collectingSending)
        
        do {
            // Send data using async method
            try await networkService.sendBatteryData(batteryData)
            
            // Update UI on main thread
            await MainActor.run {
                handleSuccessfulCollection()
            }
            
            return true
            
        } catch {
            // Update UI on main thread
            await MainActor.run {
                if let networkError = error as? NetworkError {
                    handleFailedCollection(networkError)
                } else {
                    handleFailedCollection(NetworkError.unexpectedError(error.localizedDescription))
                }
            }
            
            return false
        }
    }
    
    // MARK: - Data Collection (Legacy Combine Version for Timer)
    
    private func performSingleCollection(completion: @escaping (Bool) -> Void) {
        Task {
            let success = await performSingleCollectionAsync()
            completion(success)
        }
    }
    
    // MARK: - Battery Data Creation
    
    private func getCurrentBatteryData() -> BatteryData {
        let device = UIDevice.current
        device.isBatteryMonitoringEnabled = true
        
        // Use the BatteryData's init() method which handles all the device data
        return BatteryData()
    }
    
    // MARK: - Result Handlers
    
    private func handleSuccessfulCollection() {
        collectionCount += 1
        lastCollectionTime = Date()
        lastError = nil
        
        print(Strings.Network.uploadSuccess(collectionCount))
    }
    
    private func handleFailedCollection(_ error: NetworkError) {
        lastError = Strings.NetworkError.uploadFailed(error.localizedDescription)
        print(Strings.Network.uploadFailed(error.localizedDescription))
        
        // Don't stop collection on network errors, just log them
        // The timer will try again in the next cycle
    }
}

// MARK: - App Lifecycle Support

extension BatteryDataService {
    
    func handleAppDidEnterBackground() {
        print(Strings.Lifecycle.appBackground)
        if isCollecting {
            scheduleBackgroundRefresh()
        }
    }
    
    func handleAppWillEnterForeground() {
        print(Strings.Lifecycle.appForeground)
        if isCollecting {
            // Restart foreground timer if needed
            if collectionTimer == nil {
                startForegroundTimer()
            }
        }
    }
}
