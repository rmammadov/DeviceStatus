//
//  HomeView.swift
//  DeviceStatus
//
//  Created by Rahman Mammadov on 09.08.2025.
//

// ================================
// MARK: - Views/HomeView.swift
// ================================

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 8) {
                    Image(systemName: "battery.100")
                        .font(.system(size: 50))
                        .foregroundColor(.green)
                    
                    Text(Strings.UI.batteryStatus)
                        .font(.title)
                        .fontWeight(.bold)
                }
                .padding(.top, 20)
                
                Spacer()
                
                // Status Card
                StatusCardView(
                    isCollecting: viewModel.isCollecting,
                    collectionCount: viewModel.collectionCount,
                    lastCollectionTime: viewModel.lastCollectionTime,
                    lastError: viewModel.lastError
                )
                
                Spacer()
                
                // Control Button - Changes based on collection state
                Button(action: viewModel.toggleCollection) {
                    HStack {
                        Image(systemName: viewModel.isCollecting ? "stop.fill" : "play.fill")
                        Text(viewModel.isCollecting ? Strings.Button.stopCollection : Strings.Button.startCollection)
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(viewModel.isCollecting ? Color.red : Color.green)
                    .cornerRadius(AppConstants.UI.buttonCornerRadius)
                    .shadow(color: viewModel.isCollecting ? .red.opacity(0.3) : .green.opacity(0.3), radius: 8)
                }
                .padding(.horizontal, AppConstants.UI.cardPadding)
                .padding(.bottom, 30)
                .scaleEffect(viewModel.isCollecting ? AppConstants.UI.buttonScaleActive : AppConstants.UI.buttonScaleInactive)
                .animation(.easeInOut(duration: AppConstants.UI.buttonAnimation), value: viewModel.isCollecting)
            }
            .navigationTitle(Strings.UI.deviceStatus)
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
