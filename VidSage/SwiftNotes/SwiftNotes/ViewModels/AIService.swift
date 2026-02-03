//
//  AIService.swift
//  VidSage
//
//  Created on 2026-02-03
//

import Foundation
import Combine
import UIKit

enum AIInsightTab: String, CaseIterable {
    case theory = "Theory"
    case formulas = "Formulas"
    case examples = "Examples"
    case askAI = "Ask AI"
    
    var icon: String {
        switch self {
        case .theory: return "book.fill"
        case .formulas: return "function"
        case .examples: return "lightbulb.fill"
        case .askAI: return "brain.head.profile"
        }
    }
}

struct AIMessage: Identifiable {
    let id = UUID()
    let content: String
    let isUser: Bool
    let timestamp: Date
}

class AIService: ObservableObject {
    @Published var isProcessing = false
    @Published var theoryContent: String = ""
    @Published var formulaContent: String = ""
    @Published var exampleContent: String = ""
    @Published var chatMessages: [AIMessage] = []
    @Published var currentQuery: String = ""
    
    private let ollamaBaseURL = "http://localhost:11434"
    private var cancellables = Set<AnyCancellable>()
    private let videoProcessor = VideoProcessor()
    
    // Process video and extract insights using Ollama with vision + transcription
    func processVideo(url: URL) {
        isProcessing = true
        
        Task {
            do {
                // Step 1: Extract frames from video
                print("Extracting frames from video...")
                let frames = try await videoProcessor.extractFrames(from: url, count: 3)
                
                // Step 2: Extract and transcribe audio
                print("Extracting audio...")
                let audioURL = try await videoProcessor.extractAudio(from: url)
                
                print("Transcribing audio...")
                let transcription = try await videoProcessor.transcribeAudio(audioURL: audioURL)
                
                // Step 3: Analyze frames with vision model
                print("Analyzing frames with LLaVA...")
                let visualAnalysis = await analyzeFramesWithVision(frames: frames)
                
                // Step 4: Combine transcription and visual analysis
                let combinedContext = """
                Video Transcription:
                \(transcription)
                
                Visual Analysis:
                \(visualAnalysis)
                """
                
                print("Generated context from video analysis")
                
                // Step 5: Generate educational insights
                await generateInsightsFromContext(context: combinedContext)
                
                // Cleanup
                try? FileManager.default.removeItem(at: audioURL)
                
            } catch {
                print("Error processing video: \(error)")
                await MainActor.run {
                    self.theoryContent = "Error analyzing video. Please try again."
                    self.isProcessing = false
                }
            }
        }
    }
    
    private func analyzeFramesWithVision(frames: [UIImage]) async -> String {
        var analyses: [String] = []
        
        for (index, frame) in frames.enumerated() {
            guard let base64Image = videoProcessor.imageToBase64(frame) else {
                continue
            }
            
            let analysis = await queryOllamaVision(
                prompt: "Describe what you see in this educational video frame. Focus on any text, diagrams, concepts, or key information visible.",
                imageBase64: base64Image
            )
            
            analyses.append("Frame \(index + 1): \(analysis)")
        }
        
        return analyses.joined(separator: "\n\n")
    }
    
    private func generateInsightsFromContext(context: String) async {
        // Generate theory based on actual video content
        await generateTheoryFromContext(context: context)
        await generateFormulasFromContext(context: context)
        await generateExamplesFromContext(context: context)
        
        await MainActor.run {
            self.isProcessing = false
        }
    }
    
    func generateTheory(topic: String) {
        let prompt = """
        You are an educational AI assistant helping a student learn about: \(topic)
        
        Provide a clear, concise explanation of the key theoretical concepts.
        Focus on:
        - Core definitions and principles
        - Why this topic is important
        - How different concepts relate to each other
        
        Keep it educational, well-structured, and suitable for note-taking.
        Format with clear sections and bullet points where appropriate.
        Limit to 3-4 paragraphs maximum.
        """
        
        queryOllama(prompt: prompt) { [weak self] response in
            DispatchQueue.main.async {
                self?.theoryContent = response
                self?.isProcessing = false
            }
        }
    }
    
    func generateFormulas(topic: String) {
        let prompt = """
        For the educational topic: \(topic)
        
        List the most important formulas, equations, or key facts that a student should memorize.
        For each formula/fact:
        - Write the formula clearly
        - Explain what each variable or component means
        - Provide context on when to use it
        
        If there are no mathematical formulas, list key definitions or important facts instead.
        Keep it concise and study-friendly. Maximum 5 items.
        """
        
        queryOllama(prompt: prompt) { [weak self] response in
            DispatchQueue.main.async {
                self?.formulaContent = response
            }
        }
    }
    
    func generateExamples(topic: String) {
        let prompt = """
        For the educational topic: \(topic)
        
        Provide 2-3 practical, real-world examples that illustrate the key concepts.
        For each example:
        - Describe the scenario clearly
        - Show how the concept applies
        - Explain the outcome or result
        
        Make examples relatable and memorable for a student studying this topic.
        Keep each example to 2-3 sentences.
        """
        
        queryOllama(prompt: prompt) { [weak self] response in
            DispatchQueue.main.async {
                self?.exampleContent = response
            }
        }
    }
    
    func sendChatMessage(_ message: String) {
        let userMessage = AIMessage(content: message, isUser: true, timestamp: Date())
        chatMessages.append(userMessage)
        currentQuery = ""
        
        let prompt = """
        You are an educational AI assistant helping students learn.
        Student question: \(message)
        Provide a clear, helpful, and educational response.
        """
        
        queryOllama(prompt: prompt) { [weak self] response in
            DispatchQueue.main.async {
                let aiMessage = AIMessage(content: response, isUser: false, timestamp: Date())
                self?.chatMessages.append(aiMessage)
            }
        }
    }
    
    private func queryOllama(prompt: String, completion: @escaping (String) -> Void) {
        guard let url = URL(string: "\(ollamaBaseURL)/api/generate") else {
            completion("Error: Invalid URL")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "model": "llama2",
            "prompt": prompt,
            "stream": false
        ]
        
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Ollama error: \(error.localizedDescription)")
                completion("Error connecting to AI service. Make sure Ollama is running.")
                return
            }
            
            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let responseText = json["response"] as? String else {
                completion("Error: Could not parse response")
                return
            }
            
            completion(responseText)
        }.resume()
    }
    
    func startOllamaService() {
        // Note: Ollama must be running on your Mac (host machine)
        // When testing on iOS Simulator, Ollama runs on the Mac and is accessible via localhost
        // To start Ollama manually, run in Terminal:
        // /opt/homebrew/bin/brew services start ollama
        
        #if os(macOS)
        // Only available on macOS
        let task = Process()
        task.launchPath = "/opt/homebrew/bin/brew"
        task.arguments = ["services", "start", "ollama"]
        
        do {
            try task.run()
        } catch {
            print("Failed to start Ollama: \(error)")
        }
        #else
        print("Note: Ollama should be running on your Mac. iOS Simulator connects to localhost.")
        print("To start Ollama, run in Terminal: brew services start ollama")
        #endif
    }
    
    // MARK: - Vision Model Functions
    
    private func queryOllamaVision(prompt: String, imageBase64: String) async -> String {
        guard let url = URL(string: "\(ollamaBaseURL)/api/generate") else {
            return "Error: Invalid URL"
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 60
        
        let body: [String: Any] = [
            "model": "llava",
            "prompt": prompt,
            "images": [imageBase64],
            "stream": false
        ]
        
        guard let httpBody = try? JSONSerialization.data(withJSONObject: body) else {
            return "Error: Could not encode request"
        }
        
        request.httpBody = httpBody
        
        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let response = json["response"] as? String {
                return response
            }
        } catch {
            print("Vision query error: \(error)")
        }
        
        return "Could not analyze frame"
    }
    
    // MARK: - Context-Based Generation
    
    private func generateTheoryFromContext(context: String) async {
        let prompt = """
        Based on the following video content analysis:
        
        \(context)
        
        Provide a clear, educational explanation of the key theoretical concepts covered in this video.
        Focus on:
        - Core definitions and principles mentioned
        - Why these topics are important
        - How different concepts relate to each other
        
        Format with clear sections. Limit to 3-4 paragraphs.
        """
        
        let response = await queryOllamaAsync(prompt: prompt)
        await MainActor.run {
            self.theoryContent = response
        }
    }
    
    private func generateFormulasFromContext(context: String) async {
        let prompt = """
        Based on the following video content analysis:
        
        \(context)
        
        Extract and list the most important formulas, equations, or key facts mentioned in the video.
        For each item:
        - Write it clearly
        - Explain what it means
        - Provide context on its importance
        
        If no formulas are present, list key definitions or important facts.
        Maximum 5 items.
        """
        
        let response = await queryOllamaAsync(prompt: prompt)
        await MainActor.run {
            self.formulaContent = response
        }
    }
    
    private func generateExamplesFromContext(context: String) async {
        let prompt = """
        Based on the following video content analysis:
        
        \(context)
        
        Provide 2-3 practical examples that relate to the concepts in this video.
        For each example:
        - Describe a relatable scenario
        - Show how the concept applies
        - Explain the outcome
        
        Keep each example to 2-3 sentences.
        """
        
        let response = await queryOllamaAsync(prompt:prompt)
        await MainActor.run {
            self.exampleContent = response
        }
    }
    
    private func queryOllamaAsync(prompt: String) async -> String {
        return await withCheckedContinuation { continuation in
            queryOllama(prompt: prompt) { response in
                continuation.resume(returning: response)
            }
        }
    }
}
