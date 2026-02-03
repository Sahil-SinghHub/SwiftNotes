// 
//  VideoPlayerPiP.swift
//  VidSage
//
//  Created on 2026-02-03
//

import SwiftUI
import AVKit
import AVFoundation

struct VideoPlayerPiP: View {
    let videoURL: URL
    let onSnapshot: (VideoSnapshot) -> Void
    
    @State private var player: AVPlayer?
    @State private var currentTime: Double = 0
    @State private var duration: Double = 0
    @State private var isPlaying = false
    @State private var showControls = true
    
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                if let player = player {
                    VideoPlayer(player: player)
                        .frame(width: 320, height: 180)
                        .cornerRadius(12)
                        .disabled(true)
                }
                
                if showControls {
                    VStack {
                        Spacer()
                        HStack(spacing: 12) {
                            Button(action: togglePlayPause) {
                                Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                                    .font(.system(size: 32))
                                    .foregroundColor(.white)
                                    .shadow(radius: 5)
                            }
                            
                            Spacer()
                            
                            Button(action: takeSnapshot) {
                                HStack(spacing: 6) {
                                    Image(systemName: "camera.fill")
                                    Text("Snap")
                                        .fontWeight(.semibold)
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(
                                    Capsule()
                                        .fill(Color.purple)
                                        .shadow(color: .purple.opacity(0.5), radius: 10)
                                )
                            }
                        }
                        .padding()
                    }
                    .frame(width: 320, height: 180)
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(.ultraThinMaterial)
                    .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
            )
        }
        .onAppear {
            setupPlayer()
        }
    }
    
    private func setupPlayer() {
        player = AVPlayer(url: videoURL)
        player?.addPeriodicTimeObserver(forInterval: CMTime(seconds: 0.5, preferredTimescale: 600), queue: .main) { time in
            currentTime = time.seconds
        }
        if let duration = player?.currentItem?.asset.duration.seconds, duration.isFinite {
            self.duration = duration
        }
    }
    
    private func togglePlayPause() {
        guard let player = player else { return }
        if isPlaying {
            player.pause()
        } else {
            player.play()
        }
        isPlaying.toggle()
    }
    
    private func takeSnapshot() {
        guard let player = player else { return }
        let asset = player.currentItem?.asset
        let imageGenerator = AVAssetImageGenerator(asset: asset!)
        imageGenerator.appliesPreferredTrackTransform = true
        let time = CMTime(seconds: currentTime, preferredTimescale: 600)
        
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let cgImage = try imageGenerator.copyCGImage(at: time, actualTime: nil)
                let uiImage = UIImage(cgImage: cgImage)
                if let imageData = uiImage.jpegData(compressionQuality: 0.8) {
                    let snapshot = VideoSnapshot(imageData: imageData, timestamp: currentTime, 
                                               position: CGPoint(x: 200, y: 200), rotation: Double.random(in: -5...5))
                    DispatchQueue.main.async { onSnapshot(snapshot) }
                }
            } catch {
                print("Error generating snapshot: \(error)")
            }
        }
    }
}
