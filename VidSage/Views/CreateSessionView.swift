//
//  CreateSessionView.swift
//  VidSage
//
//  Created on 2026-02-03
//

import SwiftUI

struct CreateSessionView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var sessionManager: SessionManager
    
    @State private var title = ""
    @State private var selectedIcon = "book.fill"
    @State private var selectedColor = Color.purple
    
    let icons = ["book.fill", "atom", "globe.americas.fill", "chevron.left.forwardslash.chevron.right", 
                 "brain.head.profile", "flask.fill", "chart.line.uptrend.xyaxis", "music.note"]
    
    let colors: [Color] = [
        .purple, .pink, .blue, .cyan, .green, .yellow, .orange, .red
    ]
    
    var body: some View {
        ZStack {
            Color(red: 0.05, green: 0.05, blue: 0.15)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Header
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    Spacer()
                    Text("New Session")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    Spacer()
                    Button(action: createSession) {
                        Text("Create")
                            .fontWeight(.semibold)
                            .foregroundColor(title.isEmpty ? .gray : .purple)
                    }
                    .disabled(title.isEmpty)
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                
                // Preview
                VStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(selectedColor.opacity(0.2))
                            .frame(width: 100, height: 100)
                        
                        Image(systemName: selectedIcon)
                            .font(.system(size: 44))
                            .foregroundColor(selectedColor)
                    }
                    
                    Text(title.isEmpty ? "Untitled" : title)
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
                .padding(.vertical, 20)
                
                // Title Input
                VStack(alignment: .leading, spacing: 8) {
                    Text("Session Title")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                    
                    TextField("e.g., Organic Chemistry", text: $title)
                        .textFieldStyle(GlassTextFieldStyle())
                }
                .padding(.horizontal, 24)
                
                // Icon Selection
                VStack(alignment: .leading, spacing: 12) {
                    Text("Choose Icon")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.horizontal, 24)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(icons, id: \.self) { icon in
                                IconButton(icon: icon, isSelected: selectedIcon == icon) {
                                    selectedIcon = icon
                                }
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                }
                
                // Color Selection
                VStack(alignment: .leading, spacing: 12) {
                    Text("Choose Color")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.horizontal, 24)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(colors, id: \.self) { color in
                                ColorButton(color: color, isSelected: selectedColor == color) {
                                    selectedColor = color
                                }
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                }
                
                Spacer()
            }
        }
    }
    
    private func createSession() {
        sessionManager.createSession(title: title, iconName: selectedIcon, coverColor: selectedColor)
        dismiss()
    }
}

struct GlassTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding()
            .background(.ultraThinMaterial)
            .cornerRadius(12)
            .foregroundColor(.white)
    }
}

struct IconButton: View {
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 28))
                .foregroundColor(isSelected ? .white : .white.opacity(0.5))
                .frame(width: 60, height: 60)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isSelected ? Color.purple.opacity(0.3) : Color.white.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(isSelected ? Color.purple : Color.clear, lineWidth: 2)
                        )
                )
        }
    }
}

struct ColorButton: View {
    let color: Color
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Circle()
                .fill(color)
                .frame(width: 50, height: 50)
                .overlay(
                    Circle()
                        .stroke(Color.white, lineWidth: isSelected ? 3 : 0)
                )
                .shadow(color: color.opacity(0.5), radius: isSelected ? 10 : 5)
        }
    }
}
