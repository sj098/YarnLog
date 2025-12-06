//
//  ICloudStatusView.swift
//  YarnLog
//
//  Created by Suvin Jeon on 12/6/25.
//

import SwiftUI

struct ICloudStatusBanner: View {
    @State private var showBanner = false
    
    var body: some View {
        VStack(spacing: 0) {
            if showBanner {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("iCloud Sync Disabled")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        Text("Sign into iCloud to sync across devices")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Button("Settings") {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    }
                    .font(.caption)
                    .buttonStyle(.bordered)
                }
                .padding()
                .background(Color.orange.opacity(0.1))
            }
        }
        .onAppear {
            checkICloudStatus()
        }
    }
    
    private func checkICloudStatus() {
        if FileManager.default.ubiquityIdentityToken == nil {
            showBanner = true
        }
    }
}
