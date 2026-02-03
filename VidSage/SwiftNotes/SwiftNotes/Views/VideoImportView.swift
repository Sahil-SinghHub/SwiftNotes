//
//  VideoImportView.swift
//  VidSage
//
//  Created on 2026-02-03
//

import SwiftUI
import PhotosUI

struct VideoImportView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var sessionManager: SessionManager
    @EnvironmentObject var aiService: AIService
    @State private var selectedItem: PhotosPickerItem?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                Image(systemName: "video.badge.plus")
                    .font(.system(size: 80))
                    .foregroundColor(.purple)
                
                Text("Import Video")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("Select a video to analyze and take notes")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                PhotosPicker(selection: $selectedItem, matching: .videos) {
                    Text("Choose from Library")
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.purple)
                        .cornerRadius(12)
                }
                .padding(.horizontal)
                .onChange(of: selectedItem) { _, newValue in
                    Task {
                        if let data = try? await newValue?.loadTransferable(type: Data.self) {
                            saveVideo(data)
                        }
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
    
    private func saveVideo(_ data: Data) {
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".mp4")
        try? data.write(to: tempURL)
        sessionManager.updateVideoURL(tempURL)
        aiService.processVideo(url: tempURL)
        dismiss()
    }
}
