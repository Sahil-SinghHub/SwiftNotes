//
//  VidSageApp.swift
//  VidSage
//
//  Created on 2026-02-03
//

import SwiftUI

@main
struct SwiftNotesApp: App {
    @StateObject private var sessionManager = SessionManager()
    @StateObject private var aiService = AIService()
    
    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(sessionManager)
                .environmentObject(aiService)
                .preferredColorScheme(.dark)
        }
    }
}

