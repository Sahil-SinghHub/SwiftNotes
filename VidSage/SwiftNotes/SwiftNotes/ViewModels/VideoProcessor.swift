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
    
    // Extract audio from video using FFmpeg
    func extractAudio(from videoURL: URL) async throws -> URL {
        let tempDir = FileManager.default.temporaryDirectory
        let audioURL = tempDir.appendingPathComponent(UUID().uuidString + ".wav")
        
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/opt/homebrew/bin/ffmpeg")
        process.arguments = [
            "-i", videoURL.path,
            "-vn",  // No video
            "-acodec", "pcm_s16le",  // WAV format
            "-ar", "16000",  // Sample rate for Whisper
            "-ac", "1",  // Mono
            "-y",  // Overwrite
            audioURL.path
        ]
        
        try process.run()
        process.waitUntilExit()
        
        guard process.terminationStatus == 0 else {
            throw NSError(domain: "VideoProcessor", code: 1, userInfo: [NSLocalizedDescriptionKey: "FFmpeg failed to extract audio"])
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
    
    // Transcribe audio using Whisper
    func transcribeAudio(audioURL: URL) async throws -> String {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/opt/homebrew/bin/whisper-cpp")
        
        let outputFile = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".txt")
        
        process.arguments = [
            "-m", "/opt/homebrew/share/whisper-cpp/ggml-base.en.bin",  // Model path
            "-f", audioURL.path,
            "-otxt",
            "-of", outputFile.deletingPathExtension().path
        ]
        
        try process.run()
        process.waitUntilExit()
        
        // Read the transcription
        if FileManager.default.fileExists(atPath: outputFile.path) {
            let transcription = try String(contentsOf: outputFile, encoding: .utf8)
            return transcription
        }
        
        return ""
    }
}
