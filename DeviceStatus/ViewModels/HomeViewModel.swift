//
//  DiagnosticsViewModel.swift
//  DeviceStatus
//
//  Created by Rahman Mammadov on 09.08.2025.
//
// ================================
// MARK: - ViewModels/HomeViewModel.swift
// ================================

import Foundation
import Combine

class HomeViewModel: ObservableObject {
    // IMPORTANT: These need to be @Published to update the UI
    @Published var isCollecting: Bool = false
    @Published var lastCollectionTime: Date?
    @Published var collectionCount: Int = 0
    @Published var lastError: String?
    
    private let batteryService: BatteryDataService
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        self.batteryService = BatteryDataService()
        setupBindings()
    }
    
    // MARK: - Setup Bindings
    
    private func setupBindings() {
        // Bind service properties to ViewModel @Published properties
        batteryService.$isCollecting
            .receive(on: DispatchQueue.main)
            .sink { [weak self] value in
                self?.isCollecting = value
            }
            .store(in: &cancellables)
        
        batteryService.$lastCollectionTime
            .receive(on: DispatchQueue.main)
            .sink { [weak self] value in
                self?.lastCollectionTime = value
            }
            .store(in: &cancellables)
        
        batteryService.$collectionCount
            .receive(on: DispatchQueue.main)
            .sink { [weak self] value in
                self?.collectionCount = value
            }
            .store(in: &cancellables)
        
        batteryService.$lastError
            .receive(on: DispatchQueue.main)
            .sink { [weak self] value in
                self?.lastError = value
            }
            .store(in: &cancellables)
    }
    
    // MARK: - User Actions
    
    func toggleCollection() {
        if isCollecting {
            batteryService.stopCollection()
        } else {
            batteryService.startCollection()
        }
    }
}
