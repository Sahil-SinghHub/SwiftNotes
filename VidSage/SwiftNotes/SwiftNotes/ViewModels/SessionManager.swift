//
//  SessionManager.swift
//  VidSage
//
//  Created on 2026-02-03
//

import Foundation
import SwiftUI
import Combine

class SessionManager: ObservableObject {
    @Published var sessions: [Session] = []
    @Published var currentSession: Session?
    @Published var currentPageIndex: Int = 0
    
    private var autoSaveTimer: AnyCancellable?
    private let saveDebounceInterval: TimeInterval = 1.0
    
    init() {
        loadSessions()
        setupAutoSave()
    }
    
    func createSession(title: String, iconName: String, coverColor: Color) {
        let newSession = Session(title: title, iconName: iconName, coverColor: coverColor)
        sessions.append(newSession)
        currentSession = newSession
        saveSessions()
    }
    
    func deleteSession(_ session: Session) {
        sessions.removeAll { $0.id == session.id }
        if currentSession?.id == session.id {
            currentSession = nil
        }
        saveSessions()
    }
    
    func selectSession(_ session: Session) {
        currentSession = session
        currentPageIndex = 0
    }
    
    func addPage() {
        guard var session = currentSession else { return }
        session.pages.append(NotePage())
        updateCurrentSession(session)
        currentPageIndex = session.pages.count - 1
    }
    
    func updateCurrentPage(_ page: NotePage) {
        guard var session = currentSession else { return }
        if currentPageIndex < session.pages.count {
            session.pages[currentPageIndex] = page
            updateCurrentSession(session)
        }
    }
    
    func addSnapshotToCurrentPage(_ snapshot: VideoSnapshot) {
        guard var session = currentSession else { return }
        if currentPageIndex < session.pages.count {
            session.pages[currentPageIndex].snapshots.append(snapshot)
            updateCurrentSession(session)
        }
    }
    
    func updateVideoURL(_ url: URL) {
        guard var session = currentSession else { return }
        session.videoURL = url
        updateCurrentSession(session)
    }
    
    private func updateCurrentSession(_ session: Session) {
        var updatedSession = session
        updatedSession.lastModified = Date()
        
        if let index = sessions.firstIndex(where: { $0.id == session.id }) {
            sessions[index] = updatedSession
        }
        currentSession = updatedSession
    }
    
    private func setupAutoSave() {
        autoSaveTimer = Timer.publish(every: saveDebounceInterval, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.saveSessions()
            }
    }
    
    private func saveSessions() {
        guard let encoded = try? JSONEncoder().encode(sessions) else { return }
        UserDefaults.standard.set(encoded, forKey: "sessions")
    }
    
    private func loadSessions() {
        guard let data = UserDefaults.standard.data(forKey: "sessions"),
              let decoded = try? JSONDecoder().decode([Session].self, from: data) else {
            // Create default sessions
            createDefaultSessions()
            return
        }
        sessions = decoded
    }
    
    private func createDefaultSessions() {
        sessions = [
            Session(title: "Organic Chem", iconName: "atom", coverColor: Color(red: 0.5, green: 0.8, blue: 0.6)),
            Session(title: "Python Basics", iconName: "chevron.left.forwardslash.chevron.right", coverColor: Color(red: 0.3, green: 0.5, blue: 0.9)),
            Session(title: "World History", iconName: "globe.americas.fill", coverColor: Color(red: 0.8, green: 0.4, blue: 0.3))
        ]
        saveSessions()
    }
}
