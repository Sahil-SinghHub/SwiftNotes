//
//  VideoProcessor.swift
//  VidSage
//
//  Created on 2026-02-03
//

import Foundation
import AVFoundation
import UIKit

class VideoProcessor {
    
    // Extract frames from video at specific intervals
    func extractFrames(from videoURL: URL, count: Int = 5) async throws -> [UIImage] {
        let asset = AVAsset(url: videoURL)
        let duration = try await asset.load(.duration)
        let durationSeconds = CMTimeGetSeconds(duration)
        
        let imageGenerator = AVAssetImageGenerator(asset: asset)
        imageGenerator.appliesPreferredTrackTransform = true
        imageGenerator.requestedTimeToleranceBefore = .zero
        imageGenerator.requestedTimeToleranceAfter = .zero
        
        var frames: [UIImage] = []
        let interval = durationSeconds / Double(count)
        
        for i in 0..<count {
            let time = CMTime(seconds: Double(i) * interval, preferredTimescale: 600)
            
            do {
                let cgImage = try imageGenerator.copyCGImage(at: time, actualTime: nil)
                let uiImage = UIImage(cgImage: cgImage)
                frames.append(uiImage)
            } catch {
                print("Error extracting frame at \(i): \(error)")
            }
        }
        
        return frames
    }
    
    // Extract audio from video - iOS Simulator compatible version
    func extractAudio(from videoURL: URL) async throws -> URL {
        // On iOS, we'll use AVAssetExportSession instead of FFmpeg
        let tempDir = FileManager.default.temporaryDirectory
        let audioURL = tempDir.appendingPathComponent(UUID().uuidString + ".m4a")
        
        let asset = AVAsset(url: videoURL)
        
        guard let exportSession = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetAppleM4A) else {
            throw NSError(domain: "VideoProcessor", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to create export session"])
        }
        
        exportSession.outputURL = audioURL
        exportSession.outputFileType = .m4a
        
        await exportSession.export()
        
        guard exportSession.status == .completed else {
            throw NSError(domain: "VideoProcessor", code: 2, userInfo: [NSLocalizedDescriptionKey: "Audio extraction failed: \(exportSession.error?.localizedDescription ?? "Unknown error")"])
        }
        
        return audioURL
    }
    
    // Convert image to base64 for Ollama vision model
    func imageToBase64(_ image: UIImage) -> String? {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            return nil
        }
        return imageData.base64EncodedString()
    }
    
    // Transcribe audio - iOS compatible version
    // Note: For iOS Simulator, we simulate transcription since Process isn't available
    // In production, you'd use Speech framework or a cloud API
    func transcribeAudio(audioURL: URL) async throws -> String {
        // For iOS Simulator, we'll provide a simulated transcription
        // In a real app, you would use Apple's Speech framework or a cloud service
        
        #if targetEnvironment(simulator)
        print("Note: Running on simulator - using simulated transcription")
        // Simulate processing time
        try await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
        
        return """
        [Simulated Transcription]
        This is a placeholder transcription for the video audio.
        In production, this would use Apple's Speech Recognition Framework
        or send audio to a Whisper API endpoint for real transcription.
        
        The video appears to contain educational content.
        """
        #else
        // On a real device, you could use Speech framework
        // For now, return a message
        print("Note: Audio transcription requires Speech framework integration")
        return "[Audio transcription available on device with Speech framework]"
        #endif
    }
}
