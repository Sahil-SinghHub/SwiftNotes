//
//  AIInsightsDrawer.swift
//  VidSage
//
//  Created on 2026-02-03
//

import SwiftUI

struct AIInsightsDrawer: View {
    @Binding var isShowing: Bool
    @EnvironmentObject var aiService: AIService
    @State private var selectedTab: AIInsightTab = .theory
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("AI Insights")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Spacer()
                
                Button(action: { isShowing = false }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            .padding(24)
            .background(Color(red: 0.1, green: 0.05, blue: 0.2))
            
            // Tab Selection
            HStack(spacing: 0) {
                ForEach(AIInsightTab.allCases, id: \.self) { tab in
                    TabButton(
                        tab: tab,
                        isSelected: selectedTab == tab
                    ) {
                        selectedTab = tab
                    }
                }
            }
            .background(Color(red: 0.15, green: 0.1, blue: 0.25))
            
            // Content
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    switch selectedTab {
                    case .theory:
                        InsightContentView(
                            title: "Theory",
                            content: aiService.theoryContent,
                            isLoading: aiService.isProcessing
                        )
                    case .formulas:
                        InsightContentView(
                            title: "Formulas",
                            content: aiService.formulaContent,
                            isLoading: aiService.isProcessing
                        )
                    case .examples:
                        InsightContentView(
                            title: "Examples",
                            content: aiService.exampleContent,
                            isLoading: aiService.isProcessing
                        )
                    case .askAI:
                        ChatView()
                    }
                }
                .padding(24)
            }
            .background(
                LinearGradient(
                    colors: [Color(red: 0.08, green: 0.06, blue: 0.15), Color(red: 0.12, green: 0.08, blue: 0.2)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
        .background(.ultraThinMaterial)
        .shadow(color: .black.opacity(0.5), radius: 30)
    }
}

struct TabButton: View {
    let tab: AIInsightTab
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: tab.icon)
                    .font(.system(size: 18))
                Text(tab.rawValue)
                    .font(.caption)
            }
            .foregroundColor(isSelected ? .purple : .white.opacity(0.6))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                isSelected ? Color.purple.opacity(0.2) : Color.clear
            )
        }
    }
}

struct InsightContentView: View {
    let title: String
    let content: String
    let isLoading: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if isLoading {
                HStack {
                    Spacer()
                    VStack(spacing: 12) {
                        ProgressView()
                            .tint(.purple)
                        Text("Analyzing video with AI...")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    Spacer()
                }
                .padding(.top, 40)
            } else if content.isEmpty || content.contains("Error connecting") {
                VStack(alignment: .leading, spacing: 16) {
                    Image(systemName: "video.badge.plus")
                        .font(.system(size: 48))
                        .foregroundColor(.purple.opacity(0.6))
                        .padding(.bottom, 8)
                    
                    Text("No Video Imported")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text("Import a video to generate AI-powered insights including theory explanations, key formulas, and practical examples.")
                        .foregroundColor(.white.opacity(0.7))
                        .lineSpacing(4)
                    
                    Text("Or try the 'Ask AI' tab to chat with the AI assistant.")
                        .font(.caption)
                        .foregroundColor(.purple.opacity(0.8))
                        .padding(.top, 8)
                }
                .padding(.top, 20)
            } else {
                Text(content)
                    .foregroundColor(.white)
                    .lineSpacing(6)
            }
        }
    }
}

struct ChatView: View {
    @EnvironmentObject var aiService: AIService
    
    var body: some View {
        VStack(spacing: 16) {
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(aiService.chatMessages) { message in
                        ChatBubble(message: message)
                    }
                }
            }
            
            HStack(spacing: 12) {
                TextField("Ask anything...", text: $aiService.currentQuery)
                    .textFieldStyle(GlassTextFieldStyle())
                
                Button(action: sendMessage) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.purple)
                }
                .disabled(aiService.currentQuery.isEmpty)
            }
        }
    }
    
    private func sendMessage() {
        aiService.sendChatMessage(aiService.currentQuery)
    }
}

struct ChatBubble: View {
    let message: AIMessage
    
    var body: some View {
        HStack {
            if message.isUser { Spacer() }
            
            Text(message.content)
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(message.isUser ? Color.purple.opacity(0.3) : Color.white.opacity(0.1))
                )
                .foregroundColor(.white)
            
            if !message.isUser { Spacer() }
        }
    }
}
