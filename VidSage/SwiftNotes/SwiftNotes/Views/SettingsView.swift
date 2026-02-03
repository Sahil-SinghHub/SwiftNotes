//
//  SettingsView.swift
//  VidSage
//
//  Created on 2026-02-03
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var aiService: AIService
    
    var body: some View {
        NavigationView {
            List {
                Section("AI Settings") {
                    Button("Start Ollama Service") {
                        aiService.startOllamaService()
                    }
                    
                    Text("Make sure Ollama is running with: brew services start ollama")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
