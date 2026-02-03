//
//  HomeView.swift
//  VidSage
//
//  Created on 2026-02-03
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var sessionManager: SessionManager
    @State private var showingCreateSession = false
    
    let columns = [
        GridItem(.adaptive(minimum: 160, maximum: 200), spacing: 20)
    ]
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color(red: 0.05, green: 0.05, blue: 0.15),
                    Color(red: 0.1, green: 0.05, blue: 0.2)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("VidSage")
                                .font(.system(size: 42, weight: .bold, design: .rounded))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.purple, .pink, .blue],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .shadow(color: .purple.opacity(0.5), radius: 10, x: 0, y: 5)
                            
                            Text("Your AI-Powered Learning Companion")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.7))
                        }
                        
                        Spacer()
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    
                    // Resume Last Session Card
                    if let lastSession = sessionManager.sessions.max(by: { $0.lastModified < $1.lastModified }) {
                        ResumeSessionCard(session: lastSession)
                            .onTapGesture {
                                sessionManager.selectSession(lastSession)
                            }
                            .padding(.horizontal, 24)
                    }
                    
                    // Sessions Grid
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Your Sessions")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                        
                        LazyVGrid(columns: columns, spacing: 20) {
                            ForEach(sessionManager.sessions) { session in
                                SessionBookCard(session: session)
                                    .onTapGesture {
                                        sessionManager.selectSession(session)
                                    }
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                }
                .padding(.bottom, 100)
            }
            
            // Floating Add Button
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button(action: { showingCreateSession = true }) {
                        Image(systemName: "plus")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 64, height: 64)
                            .background(
                                LinearGradient(
                                    colors: [.purple, .pink],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(Circle())
                            .shadow(color: .purple.opacity(0.6), radius: 20, x: 0, y: 10)
                    }
                    .padding(.trailing, 32)
                    .padding(.bottom, 32)
                }
            }
        }
        .sheet(isPresented: $showingCreateSession) {
            CreateSessionView()
        }
        .fullScreenCover(item: $sessionManager.currentSession) { _ in
            SessionWorkspaceView()
        }
    }
}

struct ResumeSessionCard: View {
    let session: Session
    
    var body: some View {
        HStack(spacing: 20) {
            // Icon
            ZStack {
                Circle()
                    .fill(session.coverColor.opacity(0.2))
                    .frame(width: 70, height: 70)
                
                Image(systemName: session.iconName)
                    .font(.system(size: 32))
                    .foregroundColor(session.coverColor)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text("Resume Last Session")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
                
                Text(session.title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("Last edited: \(formatDate(session.lastModified))")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.5))
            }
            
            Spacer()
            
            Image(systemName: "arrow.right.circle.fill")
                .font(.system(size: 28))
                .foregroundColor(.purple)
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            LinearGradient(
                                colors: [.purple.opacity(0.5), .pink.opacity(0.3)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        )
        .shadow(color: .purple.opacity(0.3), radius: 20, x: 0, y: 10)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

struct SessionBookCard: View {
    let session: Session
    
    var body: some View {
        VStack(spacing: 0) {
            // Book spine effect
            Rectangle()
                .fill(session.coverColor.opacity(0.8))
                .frame(height: 8)
            
            // Book cover
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            colors: [
                                session.coverColor.opacity(0.9),
                                session.coverColor.opacity(0.6)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                VStack(spacing: 12) {
                    Image(systemName: session.iconName)
                        .font(.system(size: 40))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 2)
                    
                    Text(session.title)
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 2)
                    
                    Text("\(session.pages.count) pages")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding()
            }
            .frame(height: 180)
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: session.coverColor.opacity(0.4), radius: 15, x: 5, y: 10)
        .rotation3DEffect(
            .degrees(5),
            axis: (x: 0, y: 1, z: 0),
            perspective: 0.5
        )
    }
}
