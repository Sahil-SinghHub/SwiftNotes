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
                    #if os(macOS)
                    Button("Start Ollama Service") {
                        aiService.startOllamaService()
                    }
                    #else
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Ollama Status")
                            .font(.headline)
                        Text("Ollama runs on your Mac and is accessible via localhost from the iOS Simulator.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("To start Ollama, run in Terminal on your Mac:")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("brew services start ollama")
                            .font(.caption)
                            .fontDesign(.monospaced)
                            .padding(8)
                            .background(Color.gray.opacity(0.2))
                            .cornerRadius(4)
                    }
                    #endif
                }
                
                Section("Models") {
                    HStack {
                        Text("Text Model")
                        Spacer()
                        Text("Llama2")
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("Vision Model")
                        Spacer()
                        Text("LLaVA")
                            .foregroundColor(.secondary)
                    }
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
