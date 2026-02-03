//
//  SessionWorkspaceView.swift
//  VidSage
//
//  Created on 2026-02-03
//

import SwiftUI
import PencilKit

struct SessionWorkspaceView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var sessionManager: SessionManager
    @EnvironmentObject var aiService: AIService
    
    @State private var showVideoImport = false
    @State private var showAIInsights = false
    @State private var isDrawingMode = false
    @State private var showSettings = false
    
    var body: some View {
        ZStack {
            // Background
            Color(red: 0.95, green: 0.94, blue: 0.92)
                .ignoresSafeArea()
            
            HStack(spacing: 0) {
                // Main Canvas Area
                VStack(spacing: 0) {
                    // Top Bar
                    TopBar(
                        sessionTitle: sessionManager.currentSession?.title ?? "Session",
                        onClose: { dismiss() }
                    )
                    
                    // Notebook Canvas
                    NotebookCanvasView(
                        page: currentPage,
                        isDrawingMode: $isDrawingMode,
                        onPageUpdate: { updatedPage in
                            sessionManager.updateCurrentPage(updatedPage)
                        }
                    )
                }
                
                // Side Toolbar
                SideToolbar(
                    isDrawingMode: $isDrawingMode,
                    onVideoImport: { showVideoImport = true },
                    onAIInsights: { showAIInsights.toggle() },
                    onSettings: { showSettings = true }
                )
                .frame(width: 80)
            }
            
            // Video Player PiP Overlay
            if let videoURL = sessionManager.currentSession?.videoURL {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        VideoPlayerPiP(
                            videoURL: videoURL,
                            onSnapshot: { snapshot in
                                sessionManager.addSnapshotToCurrentPage(snapshot)
                            }
                        )
                        .padding(.trailing, 100)
                        .padding(.bottom, 32)
                    }
                }
            }
            
            // AI Insights Drawer
            if showAIInsights {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                    .onTapGesture {
                        showAIInsights = false
                    }
                
                HStack {
                    Spacer()
                    AIInsightsDrawer(isShowing: $showAIInsights)
                        .frame(width: 400)
                        .transition(.move(edge: .trailing))
                }
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: showAIInsights)
        .sheet(isPresented: $showVideoImport) {
            VideoImportView()
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
    }
    
    private var currentPage: NotePage {
        guard let session = sessionManager.currentSession,
              sessionManager.currentPageIndex < session.pages.count else {
            return NotePage()
        }
        return session.pages[sessionManager.currentPageIndex]
    }
}

struct TopBar: View {
    let sessionTitle: String
    let onClose: () -> Void
    
    var body: some View {
        HStack {
            Button(action: onClose) {
                HStack(spacing: 8) {
                    Image(systemName: "chevron.left")
                    Text("Sessions")
                }
                .foregroundColor(.black.opacity(0.7))
            }
            
            Spacer()
            
            Text(sessionTitle)
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(.black.opacity(0.8))
            
            Spacer()
            
            HStack(spacing: 16) {
                Image(systemName: "clock.arrow.circlepath")
                    .foregroundColor(.green)
                Text("Auto-saved")
                    .font(.caption)
                    .foregroundColor(.black.opacity(0.6))
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .background(.ultraThinMaterial)
    }
}

struct SideToolbar: View {
    @Binding var isDrawingMode: Bool
    let onVideoImport: () -> Void
    let onAIInsights: () -> Void
    let onSettings: () -> Void
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            ToolbarButton(
                icon: isDrawingMode ? "pencil.tip.crop.circle.fill" : "pencil.tip.crop.circle",
                label: "Draw",
                color: .blue,
                isActive: isDrawingMode
            ) {
                isDrawingMode.toggle()
            }
            
            ToolbarButton(
                icon: "video.badge.plus",
                label: "Video",
                color: .purple
            ) {
                onVideoImport()
            }
            
            ToolbarButton(
                icon: "brain.head.profile",
                label: "AI",
                color: .pink
            ) {
                onAIInsights()
            }
            
            ToolbarButton(
                icon: "gearshape.fill",
                label: "Settings",
                color: .gray
            ) {
                onSettings()
            }
            
            Spacer()
        }
        .padding(.vertical, 24)
        .background(Color(red: 0.15, green: 0.15, blue: 0.2))
    }
}

struct ToolbarButton: View {
    let icon: String
    let label: String
    let color: Color
    var isActive: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                ZStack {
                    if isActive {
                        Circle()
                            .fill(color.opacity(0.2))
                            .frame(width: 50, height: 50)
                    }
                    
                    Image(systemName: icon)
                        .font(.system(size: 24))
                        .foregroundColor(isActive ? color : .white.opacity(0.7))
                }
                
                Text(label)
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.6))
            }
        }
    }
}
