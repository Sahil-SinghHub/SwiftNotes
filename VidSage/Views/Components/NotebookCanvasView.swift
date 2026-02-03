//
//  NotebookCanvasView.swift
//  VidSage
//
//  Created on 2026-02-03
//

import SwiftUI
import PencilKit

struct NotebookCanvasView: View {
    let page: NotePage
    @Binding var isDrawingMode: Bool
    let onPageUpdate: (NotePage) -> Void
    
    @State private var canvasView = PKCanvasView()
    @State private var textNotes: String
    @State private var isDraggingSnapshot: VideoSnapshot?
    
    init(page: NotePage, isDrawingMode: Binding<Bool>, onPageUpdate: @escaping (NotePage) -> Void) {
        self.page = page
        self._isDrawingMode = isDrawingMode
        self.onPageUpdate = onPageUpdate
        self._textNotes = State(initialValue: page.textNotes)
    }
    
    var body: some View {
        ZStack {
            // Notebook paper background
            NotebookPaperBackground()
            
            VStack(spacing: 0) {
                // PencilKit Canvas
                PKCanvasViewRepresentable(
                    canvasView: $canvasView,
                    data: page.canvasData,
                    isDrawingMode: isDrawingMode,
                    onDrawingChange: handleDrawingChange
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            
            // Pinned Snapshots
            ForEach(page.snapshots) { snapshot in
                PolaroidSnapshotView(snapshot: snapshot)
                    .position(snapshot.position.x == 0 && snapshot.position.y == 0 
                             ? CGPoint(x: 200, y: 200) 
                             : snapshot.position)
                    .rotationEffect(.degrees(snapshot.rotation))
            }
            
            // Text Notes Overlay (when not in drawing mode)
            if !isDrawingMode {
                VStack {
                    Spacer()
                    TextEditor(text: $textNotes)
                        .frame(height: 150)
                        .padding()
                        .background(Color.white.opacity(0.8))
                        .cornerRadius(12)
                        .padding()
                        .onChange(of: textNotes) { _, newValue in
                            var updatedPage = page
                            updatedPage.textNotes = newValue
                            onPageUpdate(updatedPage)
                        }
                }
            }
        }
    }
    
    private func handleDrawingChange(_ data: Data) {
        var updatedPage = page
        updatedPage.canvasData = data
        onPageUpdate(updatedPage)
    }
}

struct NotebookPaperBackground: View {
    var body: some View {
        ZStack {
            // Paper color
            Color(red: 0.98, green: 0.97, blue: 0.94)
            
            // Horizontal lines
            GeometryReader { geometry in
                VStack(spacing: 30) {
                    ForEach(0..<Int(geometry.size.height / 30), id: \.self) { _ in
                        Rectangle()
                            .fill(Color(red: 0.7, green: 0.85, blue: 0.95).opacity(0.3))
                            .frame(height: 1)
                    }
                }
                .padding(.top, 80)
                
                // Red margin line
                Rectangle()
                    .fill(Color.red.opacity(0.3))
                    .frame(width: 2)
                    .offset(x: 80)
            }
        }
    }
}

struct PKCanvasViewRepresentable: UIViewRepresentable {
    @Binding var canvasView: PKCanvasView
    let data: Data?
    let isDrawingMode: Bool
    let onDrawingChange: (Data) -> Void
    
    func makeUIView(context: Context) -> PKCanvasView {
        canvasView.drawingPolicy = .anyInput
        canvasView.tool = PKInkingTool(.pen, color: .black, width: 2)
        canvasView.backgroundColor = .clear
        canvasView.isOpaque = false
        canvasView.delegate = context.coordinator
        
        if let data = data, let drawing = try? PKDrawing(data: data) {
            canvasView.drawing = drawing
        }
        
        return canvasView
    }
    
    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        uiView.isUserInteractionEnabled = isDrawingMode
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onDrawingChange: onDrawingChange)
    }
    
    class Coordinator: NSObject, PKCanvasViewDelegate {
        let onDrawingChange: (Data) -> Void
        
        init(onDrawingChange: @escaping (Data) -> Void) {
            self.onDrawingChange = onDrawingChange
        }
        
        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            let data = canvasView.drawing.dataRepresentation()
            onDrawingChange(data)
        }
    }
}

struct PolaroidSnapshotView: View {
    let snapshot: VideoSnapshot
    
    var body: some View {
        VStack(spacing: 0) {
            // Tape effect at top
            Rectangle()
                .fill(Color.white.opacity(0.6))
                .frame(width: 100, height: 20)
                .overlay(
                    Rectangle()
                        .fill(Color.gray.opacity(0.1))
                        .rotationEffect(.degrees(2))
                )
                .offset(y: -10)
            
            // Polaroid frame
            VStack(spacing: 8) {
                // Image
                if let uiImage = UIImage(data: snapshot.imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 140, height: 120)
                        .clipped()
                } else {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 140, height: 120)
                }
                
                // White space for annotation
                Text(snapshot.annotation.isEmpty ? "Tap to annotate" : snapshot.annotation)
                    .font(.caption)
                    .foregroundColor(.black.opacity(0.6))
                    .frame(width: 140, height: 40)
                    .multilineTextAlignment(.center)
            }
            .padding(12)
            .background(Color.white)
            .shadow(color: .black.opacity(0.3), radius: 10, x: 3, y: 5)
        }
        .frame(width: 164, height: 200)
    }
}
